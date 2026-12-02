# ============================================================
# models.py — Application 'evaluations'
# Représente la table 'evaluations' dans MySQL
# Échelle de notation: 1 à 7 étoiles (cahier des charges)
# Une évaluation par réservation TERMINEE
# ============================================================

from django.db import models
from django.core.validators import MinValueValidator, MaxValueValidator


class Evaluation(models.Model):
    """
    Correspond à la table 'evaluations' dans MySQL.
    Une évaluation est liée à une réservation TERMINEE.
    Note de 1 à 7 étoiles selon le cahier des charges.
    """

    # Référence string vers Client
    client = models.ForeignKey(
        'users.Client',
        on_delete=models.CASCADE,
        db_column='client_id',
        related_name='evaluations'
    )
    # Référence string vers Travailleur
    travailleur = models.ForeignKey(
        'travailleurs.Travailleur',
        on_delete=models.CASCADE,
        db_column='travailleur_id',
        related_name='evaluations'
    )
    # Lien direct avec la réservation TERMINEE
    # OneToOne car une réservation = une seule évaluation
    reservation = models.OneToOneField(
        'reservations.Reservation',
        on_delete=models.CASCADE,
        db_column='reservation_id',
        related_name='evaluation'
    )
    # Note entre 1 et 7 (étoiles)
    note = models.IntegerField(
        validators=[
            MinValueValidator(1),
            MaxValueValidator(7)
        ]
    )
    commentaire   = models.TextField(blank=True, null=True)
    date_creation = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'evaluations'
        ordering = ['-date_creation']

    def __str__(self):
        return f"Évaluation {self.note}★ — {self.travailleur_id}"