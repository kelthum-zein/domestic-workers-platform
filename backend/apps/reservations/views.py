# ============================================================
# views.py — Application 'reservations'
# Contient la logique de gestion des réservations
# Envoie des notifications automatiques aux agents
# ============================================================

from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from django.shortcuts import get_object_or_404

from .models import Reservation
from .serializers import (
    ReservationSerializer,
    ReservationCreateSerializer,
    ReservationStatutSerializer,
    ReservationRemplacerSerializer
)
from apps.users.permissions import IsClient, IsAgentOrAdmin
from apps.notifications.utils import notify_agents


class ReservationListCreateView(APIView):
    """
    GET  /api/reservations/ → liste des réservations
    POST /api/reservations/ → créer une réservation (CLIENT)
    """

    def get_permissions(self):
        if self.request.method == 'POST':
            return [IsClient()]
        return [IsAuthenticated()]

    def get(self, request):
        """
        CLIENT → ses réservations / AGENT+ADMIN → toutes
        """
        if request.user.role == 'CLIENT':
            reservations = Reservation.objects.filter(
                client=request.user.client_profile
            ).order_by('-id')
        else:
            reservations = Reservation.objects.all().order_by('-id')

        serializer = ReservationSerializer(reservations, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def post(self, request):
        """
        Crée une nouvelle réservation pour le CLIENT connecté.
        La notification aux agents est gérée dans le serializer.
        """
        serializer = ReservationCreateSerializer(
            data=request.data,
            context={'request': request}
        )

        if serializer.is_valid():
            reservation = serializer.save()
            return Response({
                'message'     : 'Réservation créée avec succès.',
                'reservation' : ReservationSerializer(reservation).data
            }, status=status.HTTP_201_CREATED)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class ReservationDetailView(APIView):
    """
    GET    /api/reservations/{id}/
    → CLIENT: voit sa réservation / AGENT+ADMIN: toutes

    DELETE /api/reservations/{id}/
    → CLIENT: annule sa réservation (EN_ATTENTE only)
    """

    permission_classes = [IsAuthenticated]

    def get(self, request, pk):
        """
        Retourne les détails d'une réservation.
        Le CLIENT ne peut voir que ses propres réservations.
        """
        reservation = get_object_or_404(Reservation, id=pk)

        if request.user.role == 'CLIENT':
            if reservation.client != request.user.client_profile:
                return Response({
                    'error': 'Vous ne pouvez voir que vos propres réservations.'
                }, status=status.HTTP_403_FORBIDDEN)

        serializer = ReservationSerializer(reservation)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def delete(self, request, pk):
        """
        Annule une réservation.
        Le CLIENT ne peut annuler que ses propres réservations.
        Seulement si statut = EN_ATTENTE.
        Notification automatique envoyée à tous les agents.
        """
        reservation = get_object_or_404(Reservation, id=pk)

        # Vérification que le CLIENT annule sa propre réservation
        if request.user.role == 'CLIENT':
            if reservation.client != request.user.client_profile:
                return Response({
                    'error': 'Vous ne pouvez annuler que vos propres réservations.'
                }, status=status.HTTP_403_FORBIDDEN)

        # Vérification que la réservation est encore EN_ATTENTE
        if reservation.statut != 'EN_ATTENTE':
            return Response({
                'error': 'Impossible d\'annuler une réservation déjà confirmée.'
            }, status=status.HTTP_400_BAD_REQUEST)

        # Sauvegarde des infos avant annulation pour la notification
        client_username = reservation.client.user.username
        travailleur_nom = reservation.travailleur.nom

        # Annulation de la réservation
        reservation.statut = 'ANNULEE'
        reservation.save()

        # Le travailleur redevient DISPONIBLE
        travailleur        = reservation.travailleur
        travailleur.statut = 'DISPONIBLE'
        travailleur.save()

        # Notification automatique à tous les agents
        notify_agents(
            titre="Réservation annulée",
            message=(
                f"Le client {client_username} a annulé "
                f"sa réservation avec {travailleur_nom}."
            )
        )

        return Response({
            'message': 'Réservation annulée avec succès.'
        }, status=status.HTTP_200_OK)


class ReservationStatutView(APIView):
    """
    PUT /api/reservations/{id}/statut/
    Modifie le statut d'une réservation (AGENT/ADMIN uniquement).
    """

    permission_classes = [IsAgentOrAdmin]

    def put(self, request, pk):
        """
        Change le statut de la réservation.
        """
        reservation = get_object_or_404(Reservation, id=pk)
        serializer  = ReservationStatutSerializer(
            reservation,
            data=request.data,
            partial=True
        )

        if serializer.is_valid():
            reservation = serializer.save()
            return Response({
                'message'     : 'Statut mis à jour avec succès.',
                'reservation' : ReservationSerializer(reservation).data
            }, status=status.HTTP_200_OK)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class ReservationRemplacerView(APIView):
    """
    PUT /api/reservations/{id}/travailleur/
    Remplace le travailleur d'une réservation (AGENT/ADMIN).
    """

    permission_classes = [IsAgentOrAdmin]

    def put(self, request, pk):
        """
        Remplace le travailleur de la réservation.
        """
        reservation = get_object_or_404(Reservation, id=pk)
        serializer  = ReservationRemplacerSerializer(
            reservation,
            data=request.data,
            partial=True
        )

        if serializer.is_valid():
            reservation = serializer.save()
            return Response({
                'message'     : 'Travailleur remplacé avec succès.',
                'reservation' : ReservationSerializer(reservation).data
            }, status=status.HTTP_200_OK)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )