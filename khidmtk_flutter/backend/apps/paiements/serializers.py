# ============================================================
# serializers.py — Application 'paiements'
# Gère la validation et transformation des données des paiements
# Envoie des notifications automatiques aux agents et clients
# ============================================================

from rest_framework import serializers
from .models import Paiement
from apps.reservations.models import Reservation
from apps.notifications.utils import notify_agents, notify_client


class PaiementSerializer(serializers.ModelSerializer):
    """
    Serializer principal pour afficher les paiements.
    Utilisé pour GET — affiche tous les détails.
    Accessible uniquement par AGENT.
    """

    reservation_id  = serializers.IntegerField(
        source='reservation.id',
        read_only=True
    )
    client_username = serializers.CharField(
        source='reservation.client.user.username',
        read_only=True
    )
    travailleur_nom = serializers.CharField(
        source='reservation.travailleur.nom',
        read_only=True
    )
    service_nom = serializers.CharField(
        source='reservation.service.nom',
        read_only=True
    )

    class Meta:
        model  = Paiement
        fields = [
            'id',
            'reservation_id',
            'client_username',
            'travailleur_nom',
            'service_nom',
            'montant',
            'methode',
            'statut',
            'justificatif'
        ]


class PaiementCreateSerializer(serializers.ModelSerializer):
    """
    Serializer pour créer un paiement.
    Utilisé pour POST par CLIENT uniquement.
    Envoie une notification automatique aux agents.
    """

    class Meta:
        model  = Paiement
        fields = ['reservation', 'montant', 'methode', 'justificatif']

    def validate_montant(self, value):
        """
        Vérifie que le montant est positif
        """
        if value <= 0:
            raise serializers.ValidationError(
                "Le montant doit être supérieur à 0."
            )
        return value

    def validate_justificatif(self, value):
        """
        Vérifie que le justificatif est une image valide
        """
        if value:
            valid_extensions = ['jpg', 'jpeg', 'png', 'pdf']
            ext = value.name.split('.')[-1].lower()
            if ext not in valid_extensions:
                raise serializers.ValidationError(
                    "Format invalide. Utilisez JPG, PNG ou PDF."
                )
        return value

    def validate(self, data):
        """
        Validation globale:
        1. La réservation doit appartenir au CLIENT connecté
        2. La réservation doit être EN_ATTENTE
        3. Pas de paiement existant
        4. Si VIREMENT → justificatif obligatoire
        """
        reservation  = data.get('reservation')
        methode      = data.get('methode')
        justificatif = data.get('justificatif')

        client = self.context['request'].user.client_profile

        # Règle 1: la réservation doit appartenir au CLIENT
        if reservation.client != client:
            raise serializers.ValidationError(
                "Cette réservation ne vous appartient pas."
            )

        # Règle 2: la réservation doit être EN_ATTENTE
        if reservation.statut != 'EN_ATTENTE':
            raise serializers.ValidationError(
                "Le paiement n'est possible que pour "
                "une réservation en attente."
            )

        # Règle 3: pas de paiement existant
        if Paiement.objects.filter(reservation=reservation).exists():
            raise serializers.ValidationError(
                "Un paiement existe déjà pour cette réservation."
            )

        # Règle 4: justificatif obligatoire pour VIREMENT
        if methode == 'VIREMENT' and not justificatif:
            raise serializers.ValidationError(
                "Le justificatif est obligatoire pour un virement."
            )

        return data

    def create(self, validated_data):
        """
        Crée le paiement et notifie tous les agents.
        """
        # Création du paiement
        paiement = Paiement.objects.create(**validated_data)

        # Notification automatique à tous les agents
        client_username = paiement.reservation.client.user.username
        notify_agents(
            titre="Nouveau paiement reçu",
            message=(
                f"Le client {client_username} a effectué un paiement "
                f"de {paiement.montant} MRU par {paiement.methode}. "
                f"À vérifier."
            )
        )

        return paiement


class PaiementValiderSerializer(serializers.ModelSerializer):
    """
    Serializer pour valider ou refuser un paiement.
    Utilisé pour PUT par AGENT uniquement.

    Si VALIDE:
    → réservation devient CONFIRMEE
    → notification au client + coordonnées du travailleur

    Si REFUSE:
    → réservation devient ANNULEE
    → travailleur redevient DISPONIBLE
    → notification au client
    """

    class Meta:
        model  = Paiement
        fields = ['statut']

    def validate_statut(self, value):
        """
        Vérifie les transitions de statut valides
        """
        statut_actuel = self.instance.statut

        if statut_actuel == 'VALIDE':
            raise serializers.ValidationError(
                "Ce paiement est déjà validé."
            )

        if value not in ['VALIDE', 'REFUSE']:
            raise serializers.ValidationError(
                "Statut invalide. Valeurs acceptées: VALIDE ou REFUSE."
            )

        return value

    def update(self, instance, validated_data):
        """
        Met à jour le statut du paiement et envoie les notifications.
        """
        nouveau_statut  = validated_data.get('statut')
        instance.statut = nouveau_statut
        instance.save()

        reservation = instance.reservation
        travailleur = reservation.travailleur
        client_user = reservation.client.user

        if nouveau_statut == 'VALIDE':
            # Confirmation de la réservation
            reservation.statut = 'CONFIRMEE'
            reservation.save()

            # Notification 1: paiement validé
            notify_client(
                client_user=client_user,
                titre="Paiement validé",
                message=(
                    f"Votre paiement de {instance.montant} MRU "
                    f"a été validé avec succès."
                )
            )

            # Notification 2: réservation confirmée
            notify_client(
                client_user=client_user,
                titre="Réservation confirmée",
                message=(
                    f"Votre réservation avec {travailleur.nom} "
                    f"pour le service {reservation.service.nom} "
                    f"est confirmée."
                )
            )

            # Notification 3: coordonnées du travailleur
            telephone = travailleur.telephone or "Non disponible"
            notify_client(
                client_user=client_user,
                titre="Coordonnées du travailleur",
                message=(
                    f"Nom: {travailleur.nom}\n"
                    f"Téléphone: {telephone}\n"
                    f"Nationalité: {travailleur.nationalite or 'Non précisée'}\n"
                    f"Vous pouvez maintenant le contacter directement."
                )
            )

        elif nouveau_statut == 'REFUSE':
            # Annulation de la réservation
            reservation.statut = 'ANNULEE'
            reservation.save()

            # Travailleur redevient disponible
            travailleur.statut = 'DISPONIBLE'
            travailleur.save()

            # Notification au client
            notify_client(
                client_user=client_user,
                titre="Paiement refusé",
                message=(
                    f"Votre paiement de {instance.montant} MRU a été refusé. "
                    f"Pour réessayer, veuillez effectuer une nouvelle réservation."
                )
            )

        return instance