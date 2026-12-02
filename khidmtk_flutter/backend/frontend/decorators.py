# ============================================================
# decorators.py — Application 'frontend'
# ============================================================
# Decorateurs pour proteger les pages selon le role:
#
# - @client_required          → autorise uniquement CLIENT
# - @agent_or_admin_required  → autorise AGENT ou ADMIN
# - @admin_required           → autorise uniquement ADMIN
#
# Comportement:
# - Si l'utilisateur n'est pas connecte → redirige vers Login
# - Si l'utilisateur n'a pas le bon role → redirige vers Accueil
#   avec un message d'erreur
# ============================================================

from functools import wraps
from django.shortcuts import redirect
from django.contrib import messages


# ============================================================
# 1. CLIENT REQUIRED
# ============================================================
# Decorateur pour les pages reservees aux CLIENTS
# Exemples: Reservation, Paiement, Mes reservations, Evaluation
# ============================================================

def client_required(view_function):
    """
    Decorateur qui verifie que l'utilisateur est connecte ET a le role CLIENT.
    
    Si non connecte → redirige vers la page Login
    Si connecte mais pas CLIENT → redirige vers Accueil avec un message
    """
    
    @wraps(view_function)
    def wrapper(request, *args, **kwargs):
        
        # Cas 1: Utilisateur non connecte
        if not request.user.is_authenticated:
            messages.warning(request, "Vous devez vous connecter pour acceder a cette page.")
            return redirect('login')
        
        # Cas 2: Utilisateur connecte mais pas CLIENT
        if request.user.role != 'CLIENT':
            messages.error(request, "Cette page est reservee aux clients.")
            return redirect('accueil')
        
        # Cas 3: Tout est OK → on execute la vue
        return view_function(request, *args, **kwargs)
    
    return wrapper


# ============================================================
# 2. AGENT OR ADMIN REQUIRED
# ============================================================
# Decorateur pour les pages d'administration generales
# Exemples: Dashboard, Liste des travailleurs, Validation paiement
# ============================================================

def agent_or_admin_required(view_function):
    """
    Decorateur qui verifie que l'utilisateur est connecte ET a le role AGENT ou ADMIN.
    
    Si non connecte → redirige vers la page Login
    Si connecte mais pas AGENT/ADMIN → redirige vers Accueil avec un message
    """
    
    @wraps(view_function)
    def wrapper(request, *args, **kwargs):
        
        # Cas 1: Utilisateur non connecte
        if not request.user.is_authenticated:
            messages.warning(request, "Vous devez vous connecter pour acceder a cette page.")
            return redirect('login')
        
        # Cas 2: Utilisateur connecte mais ni AGENT ni ADMIN
        if request.user.role not in ['AGENT', 'ADMIN']:
            messages.error(request, "Cette page est reservee a l'administration.")
            return redirect('accueil')
        
        # Cas 3: Tout est OK → on execute la vue
        return view_function(request, *args, **kwargs)
    
    return wrapper


# ============================================================
# 3. ADMIN REQUIRED
# ============================================================
# Decorateur pour les pages reservees uniquement aux ADMIN
# Exemples: Gestion des agents, Gestion des clients, Suppressions
# ============================================================

def admin_required(view_function):
    """
    Decorateur qui verifie que l'utilisateur est connecte ET a le role ADMIN.
    
    Si non connecte → redirige vers la page Login
    Si connecte mais pas ADMIN → redirige vers Dashboard avec un message
    """
    
    @wraps(view_function)
    def wrapper(request, *args, **kwargs):
        
        # Cas 1: Utilisateur non connecte
        if not request.user.is_authenticated:
            messages.warning(request, "Vous devez vous connecter pour acceder a cette page.")
            return redirect('login')
        
        # Cas 2: Utilisateur connecte mais pas ADMIN
        if request.user.role != 'ADMIN':
            messages.error(request, "Cette page est reservee a l'administrateur.")
            return redirect('dashboard')
        
        # Cas 3: Tout est OK → on execute la vue
        return view_function(request, *args, **kwargs)
    
    return wrapper