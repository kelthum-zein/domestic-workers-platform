# ============================================================
# models.py — Application 'services'
# Références string pour éviter les imports circulaires
# ============================================================

from django.db import models


class Service(models.Model):
    """
    Correspond à la table 'services' dans MySQL.
    """

    nom          = models.CharField(max_length=100)
    description  = models.TextField(blank=True, null=True)
    prix_service = models.FloatField()

    class Meta:
        db_table = 'services'

    def __str__(self):
        return self.nom


class TravailleurService(models.Model):
    """
    Correspond à la table 'travailleur_services' dans MySQL.
    Table de liaison Travailleur ↔ Service.
    """

    # Référence string vers Travailleur
    travailleur = models.ForeignKey(
        'travailleurs.Travailleur',
        on_delete=models.CASCADE,
        db_column='travailleur_id',
        related_name='services_proposes'
    )
    # Référence string vers Service
    service = models.ForeignKey(
        Service,
        on_delete=models.CASCADE,
        db_column='service_id',
        related_name='travailleurs_associes'
    )
    prix_moyen = models.FloatField(blank=True, null=True)

    class Meta:
        db_table = 'travailleur_services'
        unique_together = ('travailleur', 'service')

    def __str__(self):
        return f"{self.travailleur_id} → {self.service.nom}"