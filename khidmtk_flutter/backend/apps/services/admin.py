# Enregistrement des modèles Service et TravailleurService
from django.contrib import admin
from .models import Service, TravailleurService

@admin.register(Service)
class ServiceAdmin(admin.ModelAdmin):
    list_display  = ('nom', 'prix_service')
    search_fields = ('nom',)

@admin.register(TravailleurService)
class TravailleurServiceAdmin(admin.ModelAdmin):
    list_display = ('travailleur', 'service', 'prix_moyen')