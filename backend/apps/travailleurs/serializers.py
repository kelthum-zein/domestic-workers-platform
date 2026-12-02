# ============================================================
# serializers.py — Application 'travailleurs'
# Gère la transformation des données des travailleurs
# entre Python et JSON
# La note_moyenne est calculée automatiquement
# depuis la table evaluations
# ============================================================

from rest_framework import serializers
from django.db.models import Avg
from .models import Travailleur


class TravailleurSerializer(serializers.ModelSerializer):
    """
    Serializer principal pour les travailleurs.
    Utilisé pour GET (liste et détail).
    Calcule automatiquement la note moyenne
    depuis les évaluations liées au travailleur.
    """

    # Champ calculé — non stocké en base de données
    note_moyenne = serializers.SerializerMethodField()

    class Meta:
        model  = Travailleur
        fields = [
            'id',
            'nom',
            'nationalite',
            'experience',
            'langues',
            'statut',
            'note_moyenne'
        ]

    def get_note_moyenne(self, obj):
        """
        Calcule la moyenne des notes reçues par ce travailleur.
        Retourne None si aucune évaluation n'existe encore.
        """
        # Calcul de la moyenne depuis la table evaluations
        moyenne = obj.evaluations.aggregate(
            Avg('note')
        )['note__avg']

        # Arrondi à 2 décimales si une moyenne existe
        return round(moyenne, 2) if moyenne is not None else None


class TravailleurCreateUpdateSerializer(serializers.ModelSerializer):
    """
    Serializer pour créer ou modifier un travailleur.
    Utilisé pour POST et PUT par AGENT et ADMIN.
    Valide tous les champs obligatoires.
    """

    class Meta:
        model  = Travailleur
        fields = [
            'nom',
            'nationalite',
            'experience',
            'langues',
            'statut'
        ]

    def validate_nom(self, value):
        """
        Vérifie que le nom n'est pas vide
        """
        if not value.strip():
            raise serializers.ValidationError(
                "Le nom du travailleur est obligatoire."
            )
        return value

    def validate_statut(self, value):
        """
        Vérifie que le statut est valide
        """
        if value not in ['DISPONIBLE', 'INDISPONIBLE']:
            raise serializers.ValidationError(
                "Le statut doit être DISPONIBLE ou INDISPONIBLE."
            )
        return value


class TravailleurStatutSerializer(serializers.ModelSerializer):
    """
    Serializer pour modifier uniquement le statut du travailleur.
    Utilisé pour PATCH /api/travailleurs/{id}/statut/
    par AGENT et ADMIN.
    """

    class Meta:
        model  = Travailleur
        fields = ['statut']

    def validate_statut(self, value):
        """
        Vérifie que le statut est valide
        """
        if value not in ['DISPONIBLE', 'INDISPONIBLE']:
            raise serializers.ValidationError(
                "Le statut doit être DISPONIBLE ou INDISPONIBLE."
            )
        return value