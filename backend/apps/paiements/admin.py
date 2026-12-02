# Enregistrement du modèle Paiement dans l'administration
from django.contrib import admin
from .models import Paiement

@admin.register(Paiement)
class PaiementAdmin(admin.ModelAdmin):
    list_display = ('id', 'reservation', 'montant', 'methode', 'statut')
    list_filter  = ('statut', 'methode')