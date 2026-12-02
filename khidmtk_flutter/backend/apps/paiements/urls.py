# ============================================================
# urls.py — Application 'paiements'
# Définit toutes les routes pour la gestion des paiements
# ============================================================

from django.urls import path
from .views import (
    PaiementListCreateView,
    PaiementDetailView,
    PaiementValiderView
)

urlpatterns = [

    # ─── Liste et création ────────────────────────────────────
    # GET  → liste de tous les paiements (AGENT uniquement)
    # POST → créer un paiement avec justificatif (CLIENT uniquement)
    path('', PaiementListCreateView.as_view(), name='paiements'),

    # ─── Détails ─────────────────────────────────────────────
    # GET → détails d'un paiement (AGENT uniquement)
    path('<int:pk>/', PaiementDetailView.as_view(), name='paiement-detail'),

    # ─── Validation ou refus ─────────────────────────────────
    # PUT → valider (VALIDE) ou refuser (REFUSE) un paiement
    # AGENT uniquement
    path('<int:pk>/valider/', PaiementValiderView.as_view(), name='paiement-valider'),
]