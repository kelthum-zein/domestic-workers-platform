# ============================================================
# urls.py — Application 'evaluations'
# Définit toutes les routes pour la gestion des évaluations
# ============================================================

from django.urls import path
from .views import (
    EvaluationListCreateView,
    EvaluationTravailleurView,
    EvaluationDeleteView
)

urlpatterns = [

    # ─── Liste et création ────────────────────────────────────
    # GET  → liste de toutes les évaluations (tous les connectés)
    # POST → créer une évaluation (CLIENT uniquement)
    path('', EvaluationListCreateView.as_view(), name='evaluations'),

    # ─── Évaluations d'un travailleur ────────────────────────
    # GET → liste des évaluations d'un travailleur spécifique
    path('travailleur/<int:travailleur_id>/', EvaluationTravailleurView.as_view(), name='evaluations-travailleur'),

    # ─── Suppression (modération) ────────────────────────────
    # DELETE → supprimer une évaluation (ADMIN uniquement)
    path('<int:pk>/', EvaluationDeleteView.as_view(), name='evaluation-delete'),
]