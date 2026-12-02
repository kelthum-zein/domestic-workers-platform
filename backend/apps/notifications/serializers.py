# ============================================================
# serializers.py — Application 'notifications'
# Gère la transformation des notifications en JSON
# ============================================================

from rest_framework import serializers
from .models import Notification


class NotificationSerializer(serializers.ModelSerializer):
    """
    Serializer principal pour afficher les notifications.
    Chaque utilisateur voit uniquement ses propres notifications.
    """

    class Meta:
        model  = Notification
        fields = [
            'id',
            'titre',
            'message',
            'lu',
            'date_creation'
        ]
        # Tous les champs sont en lecture seule
        # Les notifications sont créées automatiquement par le système
        read_only_fields = ['titre', 'message', 'date_creation']