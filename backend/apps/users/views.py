# ============================================================
# views.py — Application 'users'
# Contient la logique de toutes les vues d'authentification
# et de gestion des utilisateurs
# ============================================================

from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth import authenticate
from django.shortcuts import get_object_or_404

from .models import User, Client, Agent
from .serializers import (
    RegisterSerializer,
    UserSerializer,
    CreateAgentSerializer
)
from .permissions import IsAdmin


def get_tokens_for_user(user):
    """
    Génère les tokens JWT (access + refresh) pour un utilisateur.
    Appelée après l'inscription et la connexion.
    """
    refresh = RefreshToken.for_user(user)
    return {
        'refresh': str(refresh),
        'access' : str(refresh.access_token),
    }


class RegisterView(APIView):
    """
    Endpoint: POST /api/auth/register
    Accessible à tous — pas besoin d'être connecté.
    Crée un CLIENT uniquement.
    """

    permission_classes = [AllowAny]

    def post(self, request):
        # Validation des données via le serializer
        serializer = RegisterSerializer(data=request.data)

        if serializer.is_valid():
            # Création du CLIENT
            user = serializer.save()

            # Génération des tokens JWT
            tokens = get_tokens_for_user(user)

            return Response({
                'message': 'Inscription réussie.',
                'user'   : UserSerializer(user).data,
                'tokens' : tokens
            }, status=status.HTTP_201_CREATED)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class LoginView(APIView):
    """
    Endpoint: POST /api/auth/login
    Accessible à tous — pas besoin d'être connecté.
    Vérifie les identifiants et retourne les tokens JWT.
    """

    permission_classes = [AllowAny]

    def post(self, request):
        # Extraction des données depuis la requête
        username = request.data.get('username')
        password = request.data.get('password')

        # Vérification que les deux champs sont fournis
        if not username or not password:
            return Response({
                'error': 'Username et password sont obligatoires.'
            }, status=status.HTTP_400_BAD_REQUEST)

        # Vérification des identifiants dans la base de données
        user = authenticate(
            request,
            username=username,
            password=password
        )

        if user is None:
            return Response({
                'error': 'Username ou password incorrect.'
            }, status=status.HTTP_401_UNAUTHORIZED)

        if not user.is_active:
            return Response({
                'error': 'Ce compte est désactivé.'
            }, status=status.HTTP_403_FORBIDDEN)

        # Génération des tokens JWT
        tokens = get_tokens_for_user(user)

        return Response({
            'message': 'Connexion réussie.',
            'user'   : UserSerializer(user).data,
            'tokens' : tokens
        }, status=status.HTTP_200_OK)


class MeView(APIView):
    """
    Endpoint: GET /api/auth/me/
    Retourne les informations de l'utilisateur connecté.
    Utilisé par Flutter pour savoir qui est connecté
    et quel est son rôle.
    """

    # Nécessite d'être connecté
    permission_classes = [IsAuthenticated]

    def get(self, request):
        # request.user contient l'utilisateur connecté
        # grâce au JWT token envoyé dans le Header
        return Response(
            UserSerializer(request.user).data,
            status=status.HTTP_200_OK
        )


class AgentListCreateView(APIView):
    """
    Endpoints:
    GET  /api/auth/agents/ → liste tous les agents (ADMIN)
    POST /api/auth/agents/ → crée un nouvel agent (ADMIN)
    """

    # Accessible uniquement par l'ADMIN
    permission_classes = [IsAdmin]

    def get(self, request):
        """
        Retourne la liste de tous les agents avec leurs informations.
        """
        # Récupération de tous les users avec le rôle AGENT
        agents = User.objects.filter(role='AGENT')
        serializer = UserSerializer(agents, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def post(self, request):
        """
        Crée un nouvel agent.
        Seul l'ADMIN peut effectuer cette action.
        """
        serializer = CreateAgentSerializer(data=request.data)

        if serializer.is_valid():
            user = serializer.save()
            return Response({
                'message': 'Agent créé avec succès.',
                'user'   : UserSerializer(user).data
            }, status=status.HTTP_201_CREATED)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class AgentDeleteView(APIView):
    """
    Endpoint: DELETE /api/auth/agents/{id}/
    Supprime un agent (ADMIN uniquement).
    """

    permission_classes = [IsAdmin]

    def delete(self, request, pk):
        """
        Supprime l'agent avec l'id donné.
        La suppression du User supprime aussi l'Agent
        grâce au CASCADE défini dans le modèle.
        """
        # Récupération de l'agent ou 404 si non trouvé
        user = get_object_or_404(User, id=pk, role='AGENT')
        user.delete()
        return Response({
            'message': 'Agent supprimé avec succès.'
        }, status=status.HTTP_200_OK)


class ClientListView(APIView):
    """
    Endpoint: GET /api/auth/clients/
    Retourne la liste de tous les clients (ADMIN uniquement).
    """

    permission_classes = [IsAdmin]

    def get(self, request):
        """
        Retourne tous les clients enregistrés.
        """
        clients = User.objects.filter(role='CLIENT')
        serializer = UserSerializer(clients, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)


class ClientDeleteView(APIView):
    """
    Endpoint: DELETE /api/auth/clients/{id}/
    Supprime un client (ADMIN uniquement).
    """

    permission_classes = [IsAdmin]

    def delete(self, request, pk):
        """
        Supprime le client avec l'id donné.
        """
        user = get_object_or_404(User, id=pk, role='CLIENT')
        user.delete()
        return Response({
            'message': 'Client supprimé avec succès.'
        }, status=status.HTTP_200_OK)