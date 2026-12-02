# Enregistrement du modèle Travailleur dans l'administration
from django.contrib import admin
from .models import Travailleur

@admin.register(Travailleur)
class TravailleurAdmin(admin.ModelAdmin):
    # Colonnes affichées dans la liste des travailleurs
    list_display  = ('nom', 'nationalite', 'statut')
    list_filter   = ('statut', 'nationalite')
    search_fields = ('nom', 'nationalite')