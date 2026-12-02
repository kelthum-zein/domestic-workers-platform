# ============================================================
# urls.py — Application 'notifications'
# Définit toutes les routes pour la gestion des notifications
# ============================================================

from django.urls import path
from .views import (
    NotificationListView,
    NotificationDetailView,
    NotificationMarkAllReadView,
    NotificationUnreadCountView
)

urlpatterns = [

    # ─── Liste des notifications ──────────────────────────────
    # GET → liste de mes notifications (les plus récentes en premier)
    path('', NotificationListView.as_view(), name='notifications'),

    # ─── Compteur de non lues ────────────────────────────────
    # GET → nombre de notifications non lues (badge dans Flutter)
    path('unread-count/', NotificationUnreadCountView.as_view(), name='notifications-unread-count'),

    # ─── Marquer toutes comme lues ───────────────────────────
    # PATCH → marquer toutes mes notifications comme lues
    path('read-all/', NotificationMarkAllReadView.as_view(), name='notifications-read-all'),

    # ─── Détail, lecture et suppression ──────────────────────
    # GET    → détails d'une notification
    # PATCH  → marquer comme lue
    # DELETE → supprimer une notification
    path('<int:pk>/', NotificationDetailView.as_view(), name='notification-detail'),
]