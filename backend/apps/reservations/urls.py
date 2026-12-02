# ============================================================
# urls.py — Application 'reservations'
# Définit toutes les routes pour la gestion des réservations
# ============================================================

from django.urls import path
from .views import (
    ReservationListCreateView,
    ReservationDetailView,
    ReservationStatutView,
    ReservationRemplacerView
)

urlpatterns = [

    # ─── Liste et création ────────────────────────────────────
    # GET  → CLIENT: ses réservations / AGENT+ADMIN: toutes
    # POST → créer une réservation (CLIENT uniquement)
    path('', ReservationListCreateView.as_view(), name='reservations'),

    # ─── Détails et annulation ───────────────────────────────
    # GET    → CLIENT: sa réservation / AGENT+ADMIN: toutes
    # DELETE → CLIENT: annuler sa réservation (EN_ATTENTE only)
    path('<int:pk>/', ReservationDetailView.as_view(), name='reservation-detail'),

    # ─── Modification du statut ───────────────────────────────
    # PUT → changer statut EN_ATTENTE→CONFIRMEE/ANNULEE (AGENT/ADMIN)
    path('<int:pk>/statut/', ReservationStatutView.as_view(), name='reservation-statut'),

    # ─── Remplacement du travailleur ─────────────────────────
    # PUT → remplacer travailleur (AGENT/ADMIN uniquement)
    path('<int:pk>/travailleur/', ReservationRemplacerView.as_view(), name='reservation-remplacer'),
]