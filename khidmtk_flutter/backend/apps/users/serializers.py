# ============================================================
# serializers.py — Application 'users'
# Gère la validation et transformation des données
# pour l'authentification et la gestion des utilisateurs
# ============================================================

from rest_framework import serializers
import re
from .models import User, Client, Agent


class UserSerializer(serializers.ModelSerializer):
    """
    Convertit un objet User en JSON.
    Utilisé pour retourner les informations de l'utilisateur
    après l'inscription, la connexion ou /me/
    """

    class Meta:
        model  = User
        fields = ['id', 'username', 'email', 'phone', 'role']


class RegisterSerializer(serializers.ModelSerializer):
    """
    Gère l'inscription d'un CLIENT uniquement.
    Valide les données et crée le User + profil Client.
    """

    # password en écriture seule — jamais retourné en JSON
    password = serializers.CharField(
        write_only=True,
        min_length=6,
        error_messages={
            'min_length': 'Le mot de passe doit contenir au moins 6 caractères.'
        }
    )

    class Meta:
        model  = User
        fields = ['username', 'password', 'email', 'phone', 'role']

    def validate_username(self, value):
        """
        Vérifie que le nom d'utilisateur n'existe pas déjà
        """
        if User.objects.filter(username=value).exists():
            raise serializers.ValidationError(
                "Ce nom d'utilisateur est déjà utilisé."
            )
        return value

    def validate_email(self, value):
        """
        Vérifie que l'email n'est pas déjà utilisé
        """
        if value and User.objects.filter(email=value).exists():
            raise serializers.ValidationError(
                "Cet email est déjà utilisé."
            )
        return value

    def validate_phone(self, value):
        """
        Vérifie que le numéro est mauritanien valide:
        - Exactement 8 chiffres
        - Commence par 2, 3 ou 4
        Exemples: 22001234 / 36001234 / 44001234
        """
        if value:
            if not re.match(r'^[234]\d{7}$', value):
                raise serializers.ValidationError(
                    "Numéro invalide. Doit être un numéro mauritanien "
                    "de 8 chiffres commençant par 2, 3 ou 4. "
                    "Exemple: 22001234"
                )
        return value

    def validate_role(self, value):
        """
        Seul le rôle CLIENT est autorisé via l'inscription publique.
        Les AGENT sont créés par l'ADMIN uniquement.
        """
        if value != 'CLIENT':
            raise serializers.ValidationError(
                "L'inscription publique est réservée aux clients uniquement."
            )
        return value

    def create(self, validated_data):
        """
        Crée le User avec mot de passe haché,
        puis crée automatiquement le profil Client.
        """
        user = User.objects.create_user(
            username=validated_data['username'],
            password=validated_data['password'],
            email=validated_data.get('email', None),
            phone=validated_data.get('phone', None),
            role='CLIENT'
        )
        # Création automatique du profil Client
        Client.objects.create(user=user)
        return user


class CreateAgentSerializer(serializers.ModelSerializer):
    """
    Gère la création d'un AGENT par l'ADMIN uniquement.
    Séparé de RegisterSerializer pour plus de clarté et sécurité.
    """

    password = serializers.CharField(
        write_only=True,
        min_length=6,
        error_messages={
            'min_length': 'Le mot de passe doit contenir au moins 6 caractères.'
        }
    )

    class Meta:
        model  = User
        fields = ['username', 'password', 'email', 'phone']

    def validate_username(self, value):
        """
        Vérifie que le nom d'utilisateur n'existe pas déjà
        """
        if User.objects.filter(username=value).exists():
            raise serializers.ValidationError(
                "Ce nom d'utilisateur est déjà utilisé."
            )
        return value

    def validate_phone(self, value):
        """
        Vérifie que le numéro est mauritanien valide
        """
        if value:
            if not re.match(r'^[234]\d{7}$', value):
                raise serializers.ValidationError(
                    "Numéro invalide. Doit être un numéro mauritanien "
                    "de 8 chiffres commençant par 2, 3 ou 4."
                )
        return value

    def create(self, validated_data):
        """
        Crée le User avec rôle AGENT et son profil Agent.
        """
        user = User.objects.create_user(
            username=validated_data['username'],
            password=validated_data['password'],
            email=validated_data.get('email', None),
            phone=validated_data.get('phone', None),
            role='AGENT'
        )
        # Création automatique du profil Agent
        Agent.objects.create(user=user)
        return user