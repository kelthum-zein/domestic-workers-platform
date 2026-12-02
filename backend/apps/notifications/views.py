# ============================================================
# views.py — Application 'notifications'
# Contient la logique de gestion des notifications
# Chaque utilisateur voit uniquement ses propres notifications
# ============================================================

from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from django.shortcuts import get_object_or_404

from .models import Notification
from .serializers import NotificationSerializer


class NotificationListView(APIView):
    """
    GET /api/notifications/
    Retourne uniquement les notifications de l'utilisateur connecté.
    Les plus récentes en premier.
    """

    permission_classes = [IsAuthenticated]

    def get(self, request):
        """
        Retourne la liste des notifications du user connecté.
        """
        # Récupération des notifications de l'utilisateur uniquement
        notifications = Notification.objects.filter(user=request.user)
        serializer    = NotificationSerializer(notifications, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)


class NotificationDetailView(APIView):
    """
    GET    /api/notifications/{id}/
    → détails d'une notification (la sienne uniquement)
    
    PATCH  /api/notifications/{id}/
    → marquer comme lue
    
    DELETE /api/notifications/{id}/
    → supprimer une notification
    """

    permission_classes = [IsAuthenticated]

    def get(self, request, pk):
        """
        Retourne les détails d'une notification.
        L'utilisateur ne peut voir que ses propres notifications.
        """
        notification = get_object_or_404(
            Notification,
            id=pk,
            user=request.user
        )
        serializer = NotificationSerializer(notification)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def patch(self, request, pk):
        """
        Marque une notification comme lue.
        """
        notification = get_object_or_404(
            Notification,
            id=pk,
            user=request.user
        )
        notification.lu = True
        notification.save()
        return Response({
            'message'      : 'Notification marquée comme lue.',
            'notification' : NotificationSerializer(notification).data
        }, status=status.HTTP_200_OK)

    def delete(self, request, pk):
        """
        Supprime une notification de l'utilisateur connecté.
        """
        notification = get_object_or_404(
            Notification,
            id=pk,
            user=request.user
        )
        notification.delete()
        return Response({
            'message': 'Notification supprimée avec succès.'
        }, status=status.HTTP_200_OK)


class NotificationMarkAllReadView(APIView):
    """
    PATCH /api/notifications/read-all/
    Marque toutes les notifications de l'utilisateur comme lues
    """

    permission_classes = [IsAuthenticated]

    def patch(self, request):
        """
        Met à jour toutes les notifications non lues
        de l'utilisateur connecté.
        """
        # Mise à jour en masse pour de meilleures performances
        Notification.objects.filter(
            user=request.user,
            lu=False
        ).update(lu=True)

        return Response({
            'message': 'Toutes les notifications ont été marquées comme lues.'
        }, status=status.HTTP_200_OK)


class NotificationUnreadCountView(APIView):
    """
    GET /api/notifications/unread-count/
    Retourne le nombre de notifications non lues
    Utilisé par Flutter pour afficher un badge sur l'icône
    """

    permission_classes = [IsAuthenticated]

    def get(self, request):
        """
        Retourne le nombre de notifications non lues
        de l'utilisateur connecté.
        """
        count = Notification.objects.filter(
            user=request.user,
            lu=False
        ).count()

        return Response({
            'unread_count': count
        }, status=status.HTTP_200_OK)