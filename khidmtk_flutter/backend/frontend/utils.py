# ============================================================
# utils.py — Application 'frontend'
# ============================================================
# Fonctions utilitaires reutilisables dans plusieurs vues:
#
# - format_date_fr()                : formate une date en francais
# - get_client_stats()              : statistiques d'un CLIENT
# - get_dashboard_stats()           : statistiques pour le Dashboard
# - truncate_text()                 : coupe un texte trop long
# - get_unread_notifications_count(): compte les notifications non lues
# ============================================================

from datetime import date, datetime
from django.utils import timezone


# ============================================================
# 1. FORMAT DATE EN FRANCAIS
# ============================================================
# Convertit une date en format francais lisible
# Exemple: 2026-06-15 → "15 juin 2026"
# ============================================================

def format_date_fr(date_value):
    """
    Formate une date en francais.
    
    Arguments:
        date_value: objet date ou datetime de Django
    
    Retourne:
        String formate, ex: "15 juin 2026"
        Ou chaine vide si date_value est None
    """
    
    # Si la date est vide, on retourne une chaine vide
    if date_value is None:
        return ""
    
    # Dictionnaire des mois en francais
    mois_fr = {
        1: 'janvier',  2: 'fevrier', 3: 'mars',     4: 'avril',
        5: 'mai',      6: 'juin',    7: 'juillet',  8: 'aout',
        9: 'septembre',10: 'octobre',11: 'novembre',12: 'decembre'
    }
    
    # Si c'est un datetime, on prend la partie date
    if isinstance(date_value, datetime):
        date_value = date_value.date()
    
    jour = date_value.day
    mois = mois_fr[date_value.month]
    annee = date_value.year
    
    return f"{jour} {mois} {annee}"


# ============================================================
# 2. STATISTIQUES D'UN CLIENT
# ============================================================
# Calcule les statistiques d'un CLIENT pour sa page Profil
# ============================================================

def get_client_stats(user):
    """
    Calcule les statistiques d'un CLIENT.
    
    Arguments:
        user: instance du modele User (role=CLIENT)
    
    Retourne:
        Dictionnaire avec:
        - reservations_total   : nombre total de reservations
        - reservations_terminees : reservations TERMINEE
        - reservations_annulees  : reservations ANNULEE
        - evaluations_donnees    : nombre d'evaluations donnees
    """
    
    # On importe les modeles ici pour eviter les imports circulaires
    from apps.reservations.models import Reservation
    from apps.evaluations.models import Evaluation
    
    # On filtre les reservations du client
    reservations = Reservation.objects.filter(client=user)
    
    # On compte par statut
    total = reservations.count()
    terminees = reservations.filter(statut='TERMINEE').count()
    annulees = reservations.filter(statut='ANNULEE').count()
    
    # On compte les evaluations donnees
    evaluations = Evaluation.objects.filter(reservation__client=user).count()
    
    return {
        'reservations_total': total,
        'reservations_terminees': terminees,
        'reservations_annulees': annulees,
        'evaluations_donnees': evaluations,
    }


# ============================================================
# 3. STATISTIQUES DU DASHBOARD (AGENT/ADMIN)
# ============================================================
# Calcule les statistiques pour le tableau de bord
# ============================================================

def get_dashboard_stats(user):
    """
    Calcule les statistiques du Dashboard selon le role.
    
    Arguments:
        user: instance du modele User (role=AGENT ou ADMIN)
    
    Retourne:
        Dictionnaire avec les statistiques.
        Pour AGENT: stats basiques
        Pour ADMIN: stats basiques + stats avancees
    """
    
    # Imports des modeles
    from apps.users.models import User
    from apps.travailleurs.models import Travailleur
    from apps.services.models import Service
    from apps.reservations.models import Reservation
    from apps.paiements.models import Paiement
    from apps.evaluations.models import Evaluation
    
    # Date d'aujourd'hui
    aujourd_hui = timezone.now().date()
    
    # ─── Stats communes (AGENT + ADMIN) ─────────────────
    
    # Reservations aujourd'hui
    reservations_aujourdhui = Reservation.objects.filter(
        date=aujourd_hui
    ).count()
    
    # Paiements en attente de validation
    paiements_en_attente = Paiement.objects.filter(
        statut='EN_ATTENTE'
    ).count()
    
    # Travailleurs disponibles
    travailleurs_disponibles = Travailleur.objects.filter(
        statut='DISPONIBLE'
    ).count()
    
    # Paiements valides aujourd'hui
    paiements_valides_aujourdhui = Paiement.objects.filter(
        statut='VALIDE',
        date_validation__date=aujourd_hui
    ).count()
    
    # Stats de base
    stats = {
        'reservations_aujourdhui': reservations_aujourdhui,
        'paiements_en_attente': paiements_en_attente,
        'travailleurs_disponibles': travailleurs_disponibles,
        'paiements_valides_aujourdhui': paiements_valides_aujourdhui,
    }
    
    # ─── Stats supplementaires pour ADMIN ──────────────
    
    if user.role == 'ADMIN':
        stats['total_agents'] = User.objects.filter(role='AGENT').count()
        stats['total_clients'] = User.objects.filter(role='CLIENT').count()
        stats['total_travailleurs'] = Travailleur.objects.count()
        stats['total_services'] = Service.objects.count()
        stats['total_evaluations'] = Evaluation.objects.count()
    
    return stats


# ============================================================
# 4. TRUNCATE TEXT
# ============================================================
# Coupe un texte trop long et ajoute "..."
# Exemple: truncate_text("Un texte tres long", 10) → "Un texte t..."
# ============================================================

def truncate_text(text, max_length=100):
    """
    Coupe un texte s'il depasse max_length caracteres.
    
    Arguments:
        text       : le texte a couper
        max_length : longueur maximale (defaut: 100)
    
    Retourne:
        Le texte coupe avec "..." a la fin,
        ou le texte original s'il est court.
    """
    
    # Si le texte est vide, on retourne une chaine vide
    if not text:
        return ""
    
    # Si le texte est court, on le retourne tel quel
    if len(text) <= max_length:
        return text
    
    # Sinon, on coupe et on ajoute "..."
    return text[:max_length].rstrip() + "..."


# ============================================================
# 5. COMPTER LES NOTIFICATIONS NON LUES
# ============================================================
# Utilise dans la navbar pour afficher le badge de notifications
# ============================================================

def get_unread_notifications_count(user):
    """
    Compte les notifications non lues d'un utilisateur.
    
    Arguments:
        user: instance du modele User
    
    Retourne:
        Nombre entier (0 si aucune notification)
    """
    
    # Import du modele
    from apps.notifications.models import Notification
    
    # Si pas d'utilisateur connecte, on retourne 0
    if not user or not user.is_authenticated:
        return 0
    
    # On compte les notifications non lues
    count = Notification.objects.filter(
        destinataire=user,
        lu=False
    ).count()
    
    return count