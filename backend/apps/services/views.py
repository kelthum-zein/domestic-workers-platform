# ============================================================
# views.py — Application 'services'
# Contient la logique de gestion des services
# et des liaisons travailleur-service
# ============================================================

from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from django.shortcuts import get_object_or_404

from .models import Service, TravailleurService
from .serializers import (
    ServiceSerializer,
    ServiceCreateUpdateSerializer,
    TravailleurServiceSerializer,
    TravailleurServiceCreateSerializer,
    TravailleurServiceUpdateSerializer
)
from apps.users.permissions import IsAgentOrAdmin, IsAdmin


class ServiceListCreateView(APIView):
    """
    GET  /api/services/ → liste de tous les services (connectés)
    POST /api/services/ → ajouter un service (AGENT/ADMIN)
    """
    

    def get_permissions(self):
        """
        GET  → accessible à tous
        POST → AGENT/ADMIN
        """
        
        if self.request.method == 'POST':
           return [IsAgentOrAdmin()]
        from rest_framework.permissions import AllowAny
        return [AllowAny()]

    def get(self, request):
        """
        Retourne la liste de tous les services disponibles.
        """
        services   = Service.objects.all()
        serializer = ServiceSerializer(services, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def post(self, request):
        """
        Crée un nouveau service.
        Accessible uniquement par AGENT et ADMIN.
        """
        serializer = ServiceCreateUpdateSerializer(data=request.data)

        if serializer.is_valid():
            service = serializer.save()
            return Response({
                'message': 'Service ajouté avec succès.',
                'service': ServiceSerializer(service).data
            }, status=status.HTTP_201_CREATED)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class ServiceDetailView(APIView):
    """
    GET    /api/services/{id}/ → détails d'un service (connectés)
    PUT    /api/services/{id}/ → modifier un service (AGENT/ADMIN)
    DELETE /api/services/{id}/ → supprimer un service (ADMIN)
    """

    def get_permissions(self):
        """
        GET    → accessible à tous
        PUT    → AGENT/ADMIN
        DELETE → ADMIN
        """
        from rest_framework.permissions import AllowAny
        if self.request.method == 'DELETE':
            return [IsAdmin()]
        if self.request.method == 'PUT':
            return [IsAgentOrAdmin()]
        return [AllowAny()]

    def get(self, request, pk):
        """
        Retourne les détails d'un service.
        """
        service    = get_object_or_404(Service, id=pk)
        serializer = ServiceSerializer(service)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def put(self, request, pk):
        """
        Modifie un service existant.
        Accessible par AGENT et ADMIN.
        """
        service    = get_object_or_404(Service, id=pk)
        serializer = ServiceCreateUpdateSerializer(
            service,
            data=request.data,
            partial=False
        )

        if serializer.is_valid():
            service = serializer.save()
            return Response({
                'message': 'Service modifié avec succès.',
                'service': ServiceSerializer(service).data
            }, status=status.HTTP_200_OK)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )

    def delete(self, request, pk):
        """
        Supprime un service.
        Les liaisons TravailleurService sont supprimées
        automatiquement grâce au CASCADE.
        """
        service = get_object_or_404(Service, id=pk)
        service.delete()
        return Response({
            'message': 'Service supprimé avec succès.'
        }, status=status.HTTP_200_OK)


class TravailleurServiceCreateView(APIView):
    """
    POST /api/services/travailleurs/
    → lier un service à un travailleur (AGENT/ADMIN)
    """

    permission_classes = [IsAgentOrAdmin]

    def post(self, request):
        """
        Crée une liaison entre un travailleur et un service.
        """
        serializer = TravailleurServiceCreateSerializer(
            data=request.data
        )

        if serializer.is_valid():
            liaison = serializer.save()
            return Response({
                'message': 'Service lié au travailleur avec succès.',
                'liaison': TravailleurServiceSerializer(liaison).data
            }, status=status.HTTP_201_CREATED)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class TravailleurServiceListView(APIView):
    """
    GET /api/services/travailleurs/{travailleur_id}/
    → liste des services d'un travailleur (connectés)
    """


    def get_permissions(self):
        from rest_framework.permissions import AllowAny
        return [AllowAny()]

    def get(self, request, travailleur_id):
        """
        Retourne tous les services d'un travailleur spécifique.
        """
        from apps.travailleurs.models import Travailleur
        travailleur = get_object_or_404(Travailleur, id=travailleur_id)

        liaisons   = TravailleurService.objects.filter(
            travailleur=travailleur
        )
        serializer = TravailleurServiceSerializer(liaisons, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

class TravailleurServiceDetailView(APIView):
    """
    PUT    /api/services/travailleurs/{id}/
    → modifier prix_moyen d'une liaison (AGENT/ADMIN)

    DELETE /api/services/travailleurs/{id}/
    → supprimer une liaison (AGENT/ADMIN)
    """

    permission_classes = [IsAgentOrAdmin]

    def put(self, request, pk):
        """
        Modifie le prix_moyen d'une liaison
        travailleur-service existante.
        """
        liaison    = get_object_or_404(TravailleurService, id=pk)
        serializer = TravailleurServiceUpdateSerializer(
            liaison,
            data=request.data,
            partial=True
        )

        if serializer.is_valid():
            serializer.save()
            return Response({
                'message': 'Prix moyen modifié avec succès.',
                'liaison': TravailleurServiceSerializer(liaison).data
            }, status=status.HTTP_200_OK)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )

    def delete(self, request, pk):
        """
        Supprime une liaison travailleur-service.
        """
        liaison = get_object_or_404(TravailleurService, id=pk)
        liaison.delete()
        return Response({
            'message': 'Liaison supprimée avec succès.'
        }, status=status.HTTP_200_OK)