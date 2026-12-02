# ============================================================
# urls.py — Application 'services'
# Définit toutes les routes pour la gestion des services
# ============================================================

from django.urls import path
from .views import (
    ServiceListCreateView,
    ServiceDetailView,
    TravailleurServiceCreateView,
    TravailleurServiceListView,
    TravailleurServiceDetailView
)

urlpatterns = [

    # ─── Services ────────────────────────────────────────────
    # GET  → liste de tous les services (connectés)
    # POST → ajouter un service (AGENT/ADMIN)
    path('', ServiceListCreateView.as_view(), name='services'),

    # GET    → détails d'un service (connectés)
    # PUT    → modifier un service (AGENT/ADMIN)
    # DELETE → supprimer un service (ADMIN)
    path('<int:pk>/', ServiceDetailView.as_view(), name='service-detail'),

    # ─── Liaisons Travailleur-Service ────────────────────────
    # POST → lier un service à un travailleur (AGENT/ADMIN)
    path('travailleurs/', TravailleurServiceCreateView.as_view(), name='travailleur-service-create'),

    # GET → liste des services d'un travailleur (connectés)
    path('travailleurs/<int:travailleur_id>/', TravailleurServiceListView.as_view(), name='travailleur-services'),

    # PUT    → modifier prix_moyen (AGENT/ADMIN)
    # DELETE → supprimer liaison (AGENT/ADMIN)
    path('travailleurs/<int:pk>/detail/', TravailleurServiceDetailView.as_view(), name='travailleur-service-detail'),
]