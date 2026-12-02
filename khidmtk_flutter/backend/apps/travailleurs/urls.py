# ============================================================
# urls.py — Application 'travailleurs'
# Définit toutes les routes pour la gestion des travailleurs
# ============================================================

from django.urls import path
from .views import (
    TravailleurListCreateView,
    TravailleurDetailView,
    TravailleurStatutView
)

urlpatterns = [

    # ─── Liste et création ────────────────────────────────────
    # GET  → liste avec filtres (tous les connectés)
    # POST → ajouter un travailleur (AGENT/ADMIN)
    path('', TravailleurListCreateView.as_view(), name='travailleurs'),

    # ─── Détail, modification et suppression ─────────────────
    # GET    → détails d'un travailleur (tous les connectés)
    # PUT    → modifier un travailleur (AGENT/ADMIN)
    # DELETE → supprimer un travailleur (ADMIN uniquement)
    path('<int:pk>/', TravailleurDetailView.as_view(), name='travailleur-detail'),

    # ─── Modification du statut uniquement ───────────────────
    # PATCH → changer DISPONIBLE ↔ INDISPONIBLE (AGENT/ADMIN)
    path('<int:pk>/statut/', TravailleurStatutView.as_view(), name='travailleur-statut'),
]