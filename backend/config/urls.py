# ============================================================
# urls.py — Routes principales du projet Khidmatak
# ============================================================

from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    # Interface d'administration Django
    path('admin/', admin.site.urls),

    # Authentification DRF Browser — pour les tests
    path('api-auth/', include('rest_framework.urls')),

    # Routes API — authentification et gestion des utilisateurs
    path('api/auth/', include('apps.users.urls')),

    # Routes API — travailleurs domestiques
    path('api/travailleurs/', include('apps.travailleurs.urls')),

    # Routes API — services proposés
    path('api/services/', include('apps.services.urls')),

    # Routes API — réservations
    path('api/reservations/', include('apps.reservations.urls')),

    # Routes API — paiements
    path('api/paiements/', include('apps.paiements.urls')),

    # Routes API — évaluations
    path('api/evaluations/', include('apps.evaluations.urls')),

    # Routes API — notifications
    path('api/notifications/', include('apps.notifications.urls')),

    # Frontend — toutes les pages du site
    path('', include('frontend.urls')),

] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)