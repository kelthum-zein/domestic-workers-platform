# ============================================================
# models.py — Application 'travailleurs'
# Représente la table 'travailleurs' dans MySQL
# Un travailleur est ajouté uniquement par un Agent (bureau)
# telephone : ajouté pour contacter le travailleur après confirmation
# ============================================================

from django.db import models


class Travailleur(models.Model):
    """
    Correspond exactement à la table 'travailleurs' dans MySQL.
    Champs : id, nom, nationalite, experience, langues, statut, telephone
    """

    STATUT_CHOICES = [
        ('DISPONIBLE',   'Disponible'),
        ('INDISPONIBLE', 'Indisponible'),
    ]

    # Champs correspondent exactement aux colonnes MySQL
    nom         = models.CharField(max_length=100)
    nationalite = models.CharField(max_length=50, blank=True, null=True)
    experience  = models.TextField(blank=True, null=True)
    langues     = models.TextField(blank=True, null=True)
    statut      = models.CharField(
        max_length=15,
        choices=STATUT_CHOICES,
        default='DISPONIBLE'
    )

    # Numéro de téléphone du travailleur
    # Envoyé au CLIENT après confirmation de la réservation
    telephone = models.CharField(
        max_length=20,
        blank=True,
        null=True
    )

    class Meta:
        db_table = 'travailleurs'

    def __str__(self):
        return f"{self.nom} — {self.statut}"