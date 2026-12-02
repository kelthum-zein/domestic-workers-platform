# ============================================================
# urls.py — Application 'users'
# Définit toutes les routes d'authentification
# et de gestion des utilisateurs
# ============================================================

from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from .views import (
    RegisterView,
    LoginView,
    MeView,
    AgentListCreateView,
    AgentDeleteView,
    ClientListView,
    ClientDeleteView
)

urlpatterns = [

    # ─── PUBLIC — accessible sans token ──────────────────────
    # Inscription d'un nouveau CLIENT
    path('register/', RegisterView.as_view(), name='register'),

    # Connexion pour tous les rôles
    path('login/', LoginView.as_view(), name='login'),

    # Renouvellement du token d'accès
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),

    # ─── AUTHENTICATED — nécessite token ─────────────────────
    # Informations de l'utilisateur connecté
    path('me/', MeView.as_view(), name='me'),

    # ─── ADMIN uniquement ────────────────────────────────────
    # Liste et création des agents
    path('agents/', AgentListCreateView.as_view(), name='agents'),

    # Suppression d'un agent par son id
    path('agents/<int:pk>/', AgentDeleteView.as_view(), name='agent-delete'),

    # Liste des clients
    path('clients/', ClientListView.as_view(), name='clients'),

    # Suppression d'un client par son id
    path('clients/<int:pk>/', ClientDeleteView.as_view(), name='client-delete'),
]