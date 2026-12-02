# ============================================================
# views.py — Application 'paiements'
# Contient la logique de gestion des paiements
# CLIENT crée et voit ses paiements
# AGENT voit tous les paiements et les valide
# ============================================================

from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser
from django.shortcuts import get_object_or_404

from .models import Paiement
from .serializers import (
    PaiementSerializer,
    PaiementCreateSerializer,
    PaiementValiderSerializer
)
from apps.users.permissions import IsAgent


class PaiementListCreateView(APIView):
    """
    GET  /api/paiements/ → liste des paiements
    POST /api/paiements/ → créer un paiement (CLIENT)

    CLIENT → voit uniquement ses propres paiements
    AGENT → voit tous les paiements
    """

    # Pour accepter les fichiers uploadés (justificatif)
    parser_classes = [MultiPartParser, FormParser, JSONParser]
    permission_classes = [IsAuthenticated]

    def get(self, request):
        """
        CLIENT → retourne uniquement ses paiements
        AGENT → retourne tous les paiements
        """
        if request.user.role == 'CLIENT':
            # Le client voit uniquement ses propres paiements
            paiements = Paiement.objects.filter(
                reservation__client=request.user.client_profile
            ).order_by('-id')
        elif request.user.role == 'AGENT':
            # L'agent voit tous les paiements
            paiements = Paiement.objects.all().order_by('-id')
        else:
            # ADMIN ne voit pas les paiements
            return Response({
                'detail': 'Accès réservé aux clients et agents.'
            }, status=status.HTTP_403_FORBIDDEN)

        serializer = PaiementSerializer(paiements, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def post(self, request):
        """
        Crée un nouveau paiement pour le CLIENT connecté.
        Envoie automatiquement une notification aux agents.
        """
        # Vérification que c'est bien un CLIENT
        if request.user.role != 'CLIENT':
            return Response({
                'detail': 'Seuls les clients peuvent créer un paiement.'
            }, status=status.HTTP_403_FORBIDDEN)

        serializer = PaiementCreateSerializer(
            data=request.data,
            context={'request': request}
        )

        if serializer.is_valid():
            paiement = serializer.save()
            return Response({
                'message'  : 'Paiement envoyé avec succès. En attente de vérification.',
                'paiement' : PaiementSerializer(paiement).data
            }, status=status.HTTP_201_CREATED)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class PaiementDetailView(APIView):
    """
    GET /api/paiements/{id}/
    → CLIENT: voit uniquement son paiement
    → AGENT: voit n'importe quel paiement
    """

    permission_classes = [IsAuthenticated]

    def get(self, request, pk):
        """
        Retourne les détails d'un paiement.
        Le CLIENT ne peut voir que ses propres paiements.
        """
        paiement = get_object_or_404(Paiement, id=pk)

        # CLIENT ne peut voir que ses propres paiements
        if request.user.role == 'CLIENT':
            if paiement.reservation.client != request.user.client_profile:
                return Response({
                    'detail': 'Vous ne pouvez voir que vos propres paiements.'
                }, status=status.HTTP_403_FORBIDDEN)

        # ADMIN n'a pas accès aux paiements
        if request.user.role == 'ADMIN':
            return Response({
                'detail': 'Accès réservé aux clients et agents.'
            }, status=status.HTTP_403_FORBIDDEN)

        serializer = PaiementSerializer(paiement)
        return Response(serializer.data, status=status.HTTP_200_OK)


class PaiementValiderView(APIView):
    """
    PUT /api/paiements/{id}/valider/
    → valider ou refuser un paiement (AGENT uniquement)
    """

    permission_classes = [IsAgent]

    def put(self, request, pk):
        """
        Met à jour le statut du paiement.
        Si VALIDE → réservation CONFIRMEE + notifications client
        Si REFUSE → réservation ANNULEE + travailleur DISPONIBLE
        """
        paiement   = get_object_or_404(Paiement, id=pk)
        serializer = PaiementValiderSerializer(
            paiement,
            data=request.data,
            partial=True
        )

        if serializer.is_valid():
            paiement = serializer.save()
            return Response({
                'message'  : 'Paiement traité avec succès.',
                'paiement' : PaiementSerializer(paiement).data
            }, status=status.HTTP_200_OK)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )