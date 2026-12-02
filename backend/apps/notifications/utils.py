# ============================================================
# utils.py — Application 'notifications'
# Fonctions utilitaires pour créer des notifications
# automatiquement depuis n'importe quelle partie du projet
# ============================================================

from .models import Notification
from apps.users.models import User


def notify_agents(titre, message):
    """
    Envoie une notification à TOUS les agents du système.
    
    Utilisée quand:
    - Un client crée une réservation
    - Un client envoie un paiement
    - Un client annule sa réservation
    
    Arguments:
        titre   : titre court de la notification
        message : message détaillé
    """
    # Récupération de tous les utilisateurs avec le rôle AGENT
    agents = User.objects.filter(role='AGENT')

    # Création d'une notification pour chaque agent
    for agent in agents:
        Notification.objects.create(
            user=agent,
            titre=titre,
            message=message
        )


def notify_client(client_user, titre, message):
    """
    Envoie une notification à un CLIENT spécifique.
    
    Utilisée quand:
    - L'agent valide le paiement du client
    - L'agent refuse le paiement du client
    - L'agent envoie les coordonnées du travailleur
    
    Arguments:
        client_user : objet User du client destinataire
        titre       : titre court de la notification
        message     : message détaillé
    """
    Notification.objects.create(
        user=client_user,
        titre=titre,
        message=message
    )


def notify_user(user, titre, message):
    """
    Envoie une notification à un utilisateur spécifique
    quel que soit son rôle.
    Fonction générique réutilisable.
    
    Arguments:
        user    : objet User destinataire
        titre   : titre court de la notification
        message : message détaillé
    """
    Notification.objects.create(
        user=user,
        titre=titre,
        message=message
    )