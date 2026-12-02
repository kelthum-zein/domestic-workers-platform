# ============================================================
# models.py — Application 'reservations'
# Représente la table 'reservations' dans MySQL
# Parcours : EN_ATTENTE → CONFIRMEE → TERMINEE
#            ou ANNULEE à tout moment avant TERMINEE
# ============================================================

from django.db import models


class Reservation(models.Model):
    """
    Correspond à la table 'reservations' dans MySQL.
    Champs : id, client_id, travailleur_id, service_id, date, statut
    
    Statuts possibles:
    - EN_ATTENTE : créée mais paiement non validé
    - CONFIRMEE  : paiement validé, en cours d'exécution
    - TERMINEE   : service rendu, le client peut évaluer
    - ANNULEE    : annulée par le client ou paiement refusé
    """

    STATUT_CHOICES = [
        ('EN_ATTENTE', 'En attente'),
        ('CONFIRMEE',  'Confirmée'),
        ('TERMINEE',   'Terminée'),
        ('ANNULEE',    'Annulée'),
    ]

    # FK vers clients(id) — correspond à client_id dans MySQL
    client = models.ForeignKey(
        'users.Client',
        on_delete=models.CASCADE,
        db_column='client_id',
        related_name='reservations'
    )
    # FK vers travailleurs(id)
    travailleur = models.ForeignKey(
        'travailleurs.Travailleur',
        on_delete=models.CASCADE,
        db_column='travailleur_id',
        related_name='reservations'
    )
    # FK vers services(id)
    service = models.ForeignKey(
        'services.Service',
        on_delete=models.CASCADE,
        db_column='service_id',
        related_name='reservations'
    )
    date = models.DateTimeField(auto_now_add=True)
    statut = models.CharField(
        max_length=15,
        choices=STATUT_CHOICES,
        default='EN_ATTENTE'
    )

    class Meta:
        db_table = 'reservations'

    def __str__(self):
        return f"Réservation #{self.id} — {self.statut}"