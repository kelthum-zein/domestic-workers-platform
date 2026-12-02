# ============================================================
# permissions.py — Application 'users'
# Définit les permissions personnalisées selon le rôle
# Importé par TOUS les autres apps pour protéger les endpoints
# ============================================================

from rest_framework.permissions import BasePermission


class IsClient(BasePermission):
    """
    Autorise uniquement les utilisateurs avec le rôle CLIENT.
    Utilisé pour: réservations, paiements, évaluations
    """
    message = "Accès réservé aux clients uniquement."

    def has_permission(self, request, view):
        return (
            request.user.is_authenticated and
            request.user.role == 'CLIENT'
        )


class IsAgent(BasePermission):
    """
    Autorise uniquement les utilisateurs avec le rôle AGENT.
    Utilisé pour: gérer travailleurs, confirmer réservations,
    vérifier paiements
    """
    message = "Accès réservé aux agents uniquement."

    def has_permission(self, request, view):
        return (
            request.user.is_authenticated and
            request.user.role == 'AGENT'
        )


class IsAdmin(BasePermission):
    """
    Autorise uniquement les utilisateurs avec le rôle ADMIN.
    Utilisé pour: gérer agents, accéder aux archives,
    consulter statistiques
    """
    message = "Accès réservé aux administrateurs uniquement."

    def has_permission(self, request, view):
        return (
            request.user.is_authenticated and
            request.user.role == 'ADMIN'
        )


class IsAgentOrAdmin(BasePermission):
    """
    Autorise les AGENT et ADMIN.
    Utilisé pour: consulter et gérer les travailleurs
    """
    message = "Accès réservé aux agents et administrateurs."

    def has_permission(self, request, view):
        return (
            request.user.is_authenticated and
            request.user.role in ['AGENT', 'ADMIN']
        )