# ============================================================
# serializers.py — Application 'reservations'
# Gère la validation et transformation des données
# des réservations selon les règles métier du cahier des charges
# Envoie des notifications automatiques aux agents
# ============================================================

from rest_framework import serializers
from .models import Reservation
from apps.travailleurs.models import Travailleur
from apps.services.models import Service, TravailleurService
from apps.notifications.utils import notify_agents


class ReservationSerializer(serializers.ModelSerializer):
    """
    Serializer principal pour afficher les réservations.
    Utilisé pour GET — affiche tous les détails.
    """

    client_username = serializers.CharField(
        source='client.user.username',
        read_only=True
    )
    travailleur_nom = serializers.CharField(
        source='travailleur.nom',
        read_only=True
    )
    service_nom = serializers.CharField(
        source='service.nom',
        read_only=True
    )

    class Meta:
        model  = Reservation
        fields = [
            'id',
            'client_username',
            'travailleur',
            'travailleur_nom',
            'service',
            'service_nom',
            'date',
            'statut'
        ]



class ReservationCreateSerializer(serializers.ModelSerializer):
    """
    Serializer pour créer une réservation.
    Utilisé pour POST par CLIENT uniquement.
    
    Utilise transaction.atomic() + select_for_update()
    pour éviter les race conditions quand deux clients
    réservent le même travailleur simultanément.
    """

    class Meta:
        model  = Reservation
        fields = ['travailleur', 'service']


    def validate(self, data):
        """
        Validation initiale des règles métier.
        La vérification finale du statut se fait dans create()
        avec verrouillage de la base de données.
        """
        travailleur = data.get('travailleur')
        service     = data.get('service')

        # Règle 1: le service doit être lié à ce travailleur
        if not TravailleurService.objects.filter(
            travailleur=travailleur,
            service=service
        ).exists():
            raise serializers.ValidationError(
                "Ce travailleur ne propose pas ce service."
            )

        # Règle 2: pas de réservation EN_ATTENTE existante
        client = self.context['request'].user.client_profile
        if Reservation.objects.filter(
            client=client,
            travailleur=travailleur,
            service=service,
            statut='EN_ATTENTE'
        ).exists():
            raise serializers.ValidationError(
                "Vous avez déjà une réservation en attente "
                "pour ce travailleur et ce service."
            )

        return data

    def create(self, validated_data):
        """
        Crée la réservation avec verrouillage de la base de données.
        Empêche deux clients de réserver le même travailleur
        au même moment (race condition).
        """
        from django.db import transaction
        from apps.travailleurs.models import Travailleur

        client = self.context['request'].user.client_profile

        # Début de la transaction atomique
        with transaction.atomic():
            # Verrouillage du travailleur en base de données
            travailleur = Travailleur.objects.select_for_update().get(
                id=validated_data['travailleur'].id
            )

            # Vérification du statut APRÈS verrouillage
            if travailleur.statut != 'DISPONIBLE':
                raise serializers.ValidationError(
                    "Ce travailleur vient d'être réservé par un autre client."
                )

            # Création de la réservation
            reservation = Reservation.objects.create(
                client=client,
                travailleur=travailleur,
                service=validated_data['service'],
                statut='EN_ATTENTE'
            )

            # Changement du statut du travailleur
            travailleur.statut = 'INDISPONIBLE'
            travailleur.save()

        # Notification après transaction réussie
        notify_agents(
            titre="Nouvelle réservation",
            message=(
                f"Le client {client.user.username} a réservé "
                f"{travailleur.nom} pour le service "
                f"{validated_data['service'].nom}."
            )
        )

        return reservation

class ReservationStatutSerializer(serializers.ModelSerializer):
    """
    Serializer pour modifier le statut d'une réservation.
    Utilisé pour PUT par AGENT et ADMIN uniquement.
    
    Transitions logiques:
    EN_ATTENTE → CONFIRMEE (paiement validé)
    EN_ATTENTE → ANNULEE   (annulation)
    CONFIRMEE  → TERMINEE  (service rendu)
    CONFIRMEE  → ANNULEE   (annulation après confirmation)
    TERMINEE   → (figé, plus de modification possible)
    ANNULEE    → (figé, plus de modification possible)
    """

    class Meta:
        model  = Reservation
        fields = ['statut']

    def validate_statut(self, value):
        """
        Vérifie que la transition de statut est logique.
        """
        statut_actuel = self.instance.statut

        # Les statuts finaux ne peuvent plus être modifiés
        if statut_actuel == 'ANNULEE':
            raise serializers.ValidationError(
                "Impossible de modifier une réservation déjà annulée."
            )
        if statut_actuel == 'TERMINEE':
            raise serializers.ValidationError(
                "Impossible de modifier une réservation déjà terminée."
            )

        # Une réservation confirmée ne peut être que TERMINEE ou ANNULEE
        if statut_actuel == 'CONFIRMEE':
            if value == 'EN_ATTENTE':
                raise serializers.ValidationError(
                    "Impossible de repasser une réservation confirmée en attente."
                )

        # Vérification que le statut est valide
        if value not in ['EN_ATTENTE', 'CONFIRMEE', 'TERMINEE', 'ANNULEE']:
            raise serializers.ValidationError(
                "Statut invalide."
            )

        return value

    def update(self, instance, validated_data):
        """
        Met à jour le statut de la réservation.
        Si ANNULEE → travailleur redevient DISPONIBLE.
        Si TERMINEE → travailleur redevient DISPONIBLE.
        """
        nouveau_statut  = validated_data.get('statut')
        instance.statut = nouveau_statut
        instance.save()

        # Si annulation ou terminaison → travailleur redevient DISPONIBLE
        if nouveau_statut in ['ANNULEE', 'TERMINEE']:
            travailleur        = instance.travailleur
            travailleur.statut = 'DISPONIBLE'
            travailleur.save()

        return instance


class ReservationRemplacerSerializer(serializers.ModelSerializer):
    """
    Serializer pour remplacer le travailleur d'une réservation.
    Utilisé pour PUT par AGENT et ADMIN uniquement.
    """

    class Meta:
        model  = Reservation
        fields = ['travailleur']

    def validate(self, data):
        """
        Vérifie que le nouveau travailleur est DISPONIBLE
        et propose le même service.
        """
        nouveau_travailleur = data.get('travailleur')
        service             = self.instance.service

        if nouveau_travailleur.statut != 'DISPONIBLE':
            raise serializers.ValidationError(
                "Le nouveau travailleur n'est pas disponible."
            )

        if not TravailleurService.objects.filter(
            travailleur=nouveau_travailleur,
            service=service
        ).exists():
            raise serializers.ValidationError(
                "Ce travailleur ne propose pas le même service."
            )

        return data

    def update(self, instance, validated_data):
        """
        Remplace le travailleur:
        - Ancien travailleur → DISPONIBLE
        - Nouveau travailleur → INDISPONIBLE
        """
        ancien_travailleur  = instance.travailleur
        nouveau_travailleur = validated_data.get('travailleur')

        ancien_travailleur.statut = 'DISPONIBLE'
        ancien_travailleur.save()

        nouveau_travailleur.statut = 'INDISPONIBLE'
        nouveau_travailleur.save()

        instance.travailleur = nouveau_travailleur
        instance.save()

        return instance