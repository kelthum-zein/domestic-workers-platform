# ============================================================
# serializers.py — Application 'services'
# Gère la transformation des données des services
# et des liaisons travailleur-service
# ============================================================

from rest_framework import serializers
from .models import Service, TravailleurService
from apps.travailleurs.models import Travailleur


class ServiceSerializer(serializers.ModelSerializer):
    """
    Serializer principal pour les services.
    Utilisé pour GET (liste et détail).
    """

    class Meta:
        model  = Service
        fields = ['id', 'nom', 'description', 'prix_service']


class ServiceCreateUpdateSerializer(serializers.ModelSerializer):
    """
    Serializer pour créer ou modifier un service.
    Utilisé pour POST et PUT par AGENT et ADMIN.
    """

    class Meta:
        model  = Service
        fields = ['nom', 'description', 'prix_service']

    def validate_nom(self, value):
        """
        Vérifie que le nom du service n'est pas vide
        """
        if not value.strip():
            raise serializers.ValidationError(
                "Le nom du service est obligatoire."
            )
        return value

    def validate_prix_service(self, value):
        """
        Vérifie que le prix est positif
        """
        if value <= 0:
            raise serializers.ValidationError(
                "Le prix du service doit être supérieur à 0."
            )
        return value


class TravailleurServiceSerializer(serializers.ModelSerializer):
    """
    Serializer pour afficher les services d'un travailleur.
    Affiche les détails complets du service + prix_moyen.
    Utilisé pour GET /api/services/travailleurs/{travailleur_id}/
    """

    # Inclusion des détails du service dans la réponse
    service = ServiceSerializer(read_only=True)

    class Meta:
        model  = TravailleurService
        fields = ['id', 'service', 'prix_moyen']


class TravailleurServiceCreateSerializer(serializers.ModelSerializer):
    """
    Serializer pour lier un service à un travailleur.
    Utilisé pour POST /api/services/travailleurs/
    Vérifie que la liaison n'existe pas déjà.
    """

    class Meta:
        model  = TravailleurService
        fields = ['travailleur', 'service', 'prix_moyen']

    def validate(self, data):
        """
        Vérifie que la liaison travailleur-service
        n'existe pas déjà dans la base de données.
        La contrainte UNIQUE est aussi dans MySQL
        mais on vérifie ici pour un message clair.
        """
        travailleur = data.get('travailleur')
        service     = data.get('service')

        if TravailleurService.objects.filter(
            travailleur=travailleur,
            service=service
        ).exists():
            raise serializers.ValidationError(
                "Ce travailleur propose déjà ce service."
            )
        return data

    def validate_prix_moyen(self, value):
        """
        Vérifie que le prix moyen est positif si fourni
        """
        if value is not None and value <= 0:
            raise serializers.ValidationError(
                "Le prix moyen doit être supérieur à 0."
            )
        return value


class TravailleurServiceUpdateSerializer(serializers.ModelSerializer):
    """
    Serializer pour modifier uniquement le prix_moyen
    d'une liaison travailleur-service existante.
    Utilisé pour PUT /api/services/travailleurs/{id}/
    """

    class Meta:
        model  = TravailleurService
        fields = ['prix_moyen']

    def validate_prix_moyen(self, value):
        """
        Vérifie que le prix moyen est positif
        """
        if value is not None and value <= 0:
            raise serializers.ValidationError(
                "Le prix moyen doit être supérieur à 0."
            )
        return value