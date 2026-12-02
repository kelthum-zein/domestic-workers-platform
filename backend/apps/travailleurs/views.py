# ============================================================
# views.py — Application 'travailleurs'
# Contient la logique de gestion des travailleurs
# Filtres, classement, CRUD complet
# ============================================================

from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from django.shortcuts import get_object_or_404
from django.db.models import Avg

from .models import Travailleur
from .serializers import (
    TravailleurSerializer,
    TravailleurCreateUpdateSerializer,
    TravailleurStatutSerializer
)
from apps.users.permissions import IsAgentOrAdmin, IsAdmin


class TravailleurListCreateView(APIView):
    """
    GET  /api/travailleurs/ → liste avec filtres et classement
    POST /api/travailleurs/ → ajouter un travailleur (AGENT/ADMIN)
    """

    
    def get_permissions(self):
        """
        GET  → accessible à TOUS (même sans connexion)
        POST → AGENT/ADMIN uniquement
        """
        if self.request.method == 'POST':
            return [IsAgentOrAdmin()]
        # GET accessible à tous (AllowAny)
        from rest_framework.permissions import AllowAny
        return [AllowAny()]



    def get(self, request):
        """
        Retourne la liste des travailleurs avec:
        - Filtres optionnels par paramètres URL
        - Classement: note moyenne puis disponibilité
        """

        # Récupération de tous les travailleurs
        travailleurs = Travailleur.objects.all()

        # ─── Filtres optionnels ───────────────────────────────

        # Filtre par statut (ex: ?statut=DISPONIBLE)
        statut = request.query_params.get('statut')
        if statut:
            travailleurs = travailleurs.filter(statut=statut)

        # Filtre par nationalité (ex: ?nationalite=Mauritanien)
        nationalite = request.query_params.get('nationalite')
        if nationalite:
            travailleurs = travailleurs.filter(
                nationalite__icontains=nationalite
            )

        # Filtre par langue (ex: ?langue=Français)
        langue = request.query_params.get('langue')
        if langue:
            travailleurs = travailleurs.filter(
                langues__icontains=langue
            )

        # Filtre par expérience (ex: ?experience=cuisine)
        experience = request.query_params.get('experience')
        if experience:
            travailleurs = travailleurs.filter(
                experience__icontains=experience
            )

        # Filtre par service (ex: ?service=1)
        service = request.query_params.get('service')
        if service:
            travailleurs = travailleurs.filter(
                services_proposes__service_id=service
            )

        # ─── Classement selon cahier des charges ─────────────
        # Priorité 1: note moyenne (meilleure en premier)
        # Priorité 2: statut (DISPONIBLE en premier)
        travailleurs = travailleurs.annotate(
            moyenne=Avg('evaluations__note')
        ).order_by(
            '-moyenne',    # note décroissante (7 → 1)
            'statut'       # DISPONIBLE avant INDISPONIBLE
        ).distinct()

        serializer = TravailleurSerializer(travailleurs, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def post(self, request):
        """
        Crée un nouveau travailleur.
        Accessible uniquement par AGENT et ADMIN.
        """
        serializer = TravailleurCreateUpdateSerializer(data=request.data)

        if serializer.is_valid():
            travailleur = serializer.save()
            return Response({
                'message'     : 'Travailleur ajouté avec succès.',
                'travailleur' : TravailleurSerializer(travailleur).data
            }, status=status.HTTP_201_CREATED)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class TravailleurDetailView(APIView):
    """
    GET    /api/travailleurs/{id}/ → détails d'un travailleur
    PUT    /api/travailleurs/{id}/ → modifier (AGENT/ADMIN)
    DELETE /api/travailleurs/{id}/ → supprimer (ADMIN uniquement)
    """

    
    def get_permissions(self):
        """
        GET    → accessible à tous (même sans connexion)
        PUT    → AGENT/ADMIN
        DELETE → ADMIN uniquement
        """
        from rest_framework.permissions import AllowAny
        if self.request.method == 'DELETE':
            return [IsAdmin()]
        if self.request.method == 'PUT':
            return [IsAgentOrAdmin()]
        return [AllowAny()]

    def get(self, request, pk):
        """
        Retourne les détails complets d'un travailleur.
        """
        travailleur = get_object_or_404(Travailleur, id=pk)
        serializer  = TravailleurSerializer(travailleur)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def put(self, request, pk):
        """
        Modifie les informations d'un travailleur.
        Accessible par AGENT et ADMIN.
        """
        travailleur = get_object_or_404(Travailleur, id=pk)

        # partial=False → tous les champs obligatoires
        serializer = TravailleurCreateUpdateSerializer(
            travailleur,
            data=request.data,
            partial=False
        )

        if serializer.is_valid():
            travailleur = serializer.save()
            return Response({
                'message'     : 'Travailleur modifié avec succès.',
                'travailleur' : TravailleurSerializer(travailleur).data
            }, status=status.HTTP_200_OK)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )

    def delete(self, request, pk):
        """
        Supprime un travailleur.
        Accessible uniquement par ADMIN.
        """
        travailleur = get_object_or_404(Travailleur, id=pk)
        travailleur.delete()
        return Response({
            'message': 'Travailleur supprimé avec succès.'
        }, status=status.HTTP_200_OK)


class TravailleurStatutView(APIView):
    """
    PATCH /api/travailleurs/{id}/statut/
    Modifie uniquement le statut du travailleur.
    Accessible par AGENT et ADMIN.
    """

    permission_classes = [IsAgentOrAdmin]

    def patch(self, request, pk):
        """
        Change le statut: DISPONIBLE ↔ INDISPONIBLE
        """
        travailleur = get_object_or_404(Travailleur, id=pk)

        serializer = TravailleurStatutSerializer(
            travailleur,
            data=request.data,
            partial=True
        )

        if serializer.is_valid():
            serializer.save()
            return Response({
                'message': 'Statut mis à jour avec succès.',
                'statut' : serializer.data['statut']
            }, status=status.HTTP_200_OK)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )