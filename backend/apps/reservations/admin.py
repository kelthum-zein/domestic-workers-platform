# Enregistrement du modèle Reservation dans l'administration
from django.contrib import admin
from .models import Reservation

@admin.register(Reservation)
class ReservationAdmin(admin.ModelAdmin):
    list_display  = ('id', 'client', 'travailleur', 'service', 'statut', 'date')
    list_filter   = ('statut',)
    search_fields = ('client__user__username',)