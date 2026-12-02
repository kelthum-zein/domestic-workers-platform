# ============================================================
# models.py — Application 'notifications'
# Représente le système de notifications du projet Khidmatak
# Chaque notification est liée à un utilisateur spécifique
# ============================================================

from django.db import models
from apps.users.models import User


class Notification(models.Model):
    """
    Modèle Notification — table 'notifications' dans MySQL
    Chaque utilisateur voit uniquement ses propres notifications
    
    Utilisé pour:
    - Notifier l'AGENT lors d'un nouveau paiement ou réservation
    - Notifier le CLIENT lors de la validation ou du refus
    - Envoyer les coordonnées du travailleur au CLIENT
    """

    # Lien vers l'utilisateur destinataire de la notification
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name='notifications',
        db_column='user_id'
    )

    # Titre court de la notification
    titre   = models.CharField(max_length=255)

    # Message détaillé de la notification
    message = models.TextField()

    # Indique si la notification a été lue
    lu = models.BooleanField(default=False)

    # Date de création automatique
    date_creation = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'notifications'
        # Les notifications les plus récentes en premier
        ordering = ['-date_creation']

    def __str__(self):
        return f"Notification → {self.user.username} : {self.titre}"