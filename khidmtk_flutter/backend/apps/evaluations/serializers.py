# ============================================================
# serializers.py — Application 'evaluations'
# Gère la validation et transformation des évaluations
# Note de 1 à 7 étoiles selon le cahier des charges
# Une évaluation uniquement après réservation TERMINEE
# ============================================================

from rest_framework import serializers
from .models import Evaluation
from apps.reservations.models import Reservation


class EvaluationSerializer(serializers.ModelSerializer):
    """
    Serializer principal pour afficher les évaluations.
    Utilisé pour GET — affiche tous les détails.
    """

    # Affichage des détails complets
    client_username = serializers.CharField(
        source='client.user.username',
        read_only=True
    )
    travailleur_nom = serializers.CharField(
        source='travailleur.nom',
        read_only=True
    )

    class Meta:
        model  = Evaluation
        fields = [
            'id',
            'client_username',
            'travailleur',
            'travailleur_nom',
            'reservation',
            'note',
            'commentaire',
            'date_creation'
        ]


class EvaluationCreateSerializer(serializers.ModelSerializer):
    """
    Serializer pour créer une évaluation.
    Utilisé pour POST par CLIENT uniquement.
    Vérifie toutes les règles métier.
    """

    class Meta:
        model  = Evaluation
        fields = ['reservation', 'note', 'commentaire']

    def validate_note(self, value):
        """
        Vérifie que la note est entre 1 et 7 étoiles
        """
        if value < 1 or value > 7:
            raise serializers.ValidationError(
                "La note doit être entre 1 et 7 étoiles."
            )
        return value

    def validate(self, data):
        """
        Validation des règles métier:
        1. La réservation doit appartenir au CLIENT connecté
        2. La réservation doit être TERMINEE
        3. Pas d'évaluation existante pour cette réservation
        """
        reservation = data.get('reservation')
        client      = self.context['request'].user.client_profile

        # Règle 1: la réservation doit appartenir au CLIENT
        if reservation.client != client:
            raise serializers.ValidationError(
                "Cette réservation ne vous appartient pas."
            )

        # Règle 2: la réservation doit être TERMINEE
        if reservation.statut != 'TERMINEE':
            raise serializers.ValidationError(
                "Vous ne pouvez évaluer qu'une réservation terminée."
            )

        # Règle 3: pas d'évaluation existante
        if Evaluation.objects.filter(reservation=reservation).exists():
            raise serializers.ValidationError(
                "Vous avez déjà évalué cette réservation."
            )

        return data

    def create(self, validated_data):
        """
        Crée l'évaluation en associant automatiquement
        le client et le travailleur depuis la réservation.
        """
        reservation = validated_data['reservation']

        # Récupération automatique du client et travailleur
        # depuis la réservation
        evaluation = Evaluation.objects.create(
            client=reservation.client,
            travailleur=reservation.travailleur,
            reservation=reservation,
            note=validated_data['note'],
            commentaire=validated_data.get('commentaire', None)
        )

        return evaluation