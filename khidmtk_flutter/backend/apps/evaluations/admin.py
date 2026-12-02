# Enregistrement du modèle Evaluation dans l'administration
from django.contrib import admin
from .models import Evaluation

@admin.register(Evaluation)
class EvaluationAdmin(admin.ModelAdmin):
    list_display  = ('id', 'client', 'travailleur', 'note')
    list_filter   = ('note',)
    search_fields = ('client__user__username',)