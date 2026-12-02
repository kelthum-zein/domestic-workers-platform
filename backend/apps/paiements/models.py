# ============================================================
# models.py — Application 'paiements'
# Représente la table 'paiements' dans MySQL
# Règle : le paiement est TOUJOURS effectué AVANT la prise en charge
# Méthodes : espèces au bureau ou virement (Bankily/Masrivi)
# justificatif : preuve de paiement envoyée par le CLIENT
# ============================================================

from django.db import models


class Paiement(models.Model):
    """
    Correspond à la table 'paiements' dans MySQL.
    Champs : id, reservation_id, montant, methode, statut, justificatif
    OneToOne car chaque réservation a UN SEUL paiement
    """

    METHODE_CHOICES = [
        ('VIREMENT', 'Virement bancaire (Bankily/Masrivi)'),
        ('ESPECES',  'Espèces au bureau'),
    ]

    STATUT_CHOICES = [
        ('EN_ATTENTE', 'En attente de validation'),
        ('VALIDE',     'Validé par l\'agent'),
        ('REFUSE',     'Refusé par l\'agent'),
    ]

    # OneToOneField car reservation_id est UNIQUE dans MySQL
    reservation = models.OneToOneField(
        'reservations.Reservation',
        on_delete=models.CASCADE,
        db_column='reservation_id',
        related_name='paiement'
    )
    montant     = models.FloatField()
    methode     = models.CharField(max_length=10, choices=METHODE_CHOICES)
    statut      = models.CharField(
        max_length=10,
        choices=STATUT_CHOICES,
        default='EN_ATTENTE'
    )

    # Champ ajouté pour la preuve de paiement (image)
    # blank=True → non obligatoire pour ESPECES
    # null=True  → peut être NULL dans MySQL
    justificatif = models.ImageField(
        upload_to='justificatifs/',
        blank=True,
        null=True
    )

    class Meta:
        db_table = 'paiements'

    def __str__(self):
        return f"Paiement #{self.id} — {self.montant} MRU — {self.statut}"