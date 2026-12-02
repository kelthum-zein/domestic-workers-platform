# ============================================================
# views.py — Application 'evaluations'
# Contient la logique de gestion des évaluations
# CLIENT évalue après réservation TERMINEE
# ADMIN peut modérer (supprimer une évaluation inappropriée)
# ============================================================

from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from django.shortcuts import get_object_or_404

from .models import Evaluation
from .serializers import (
    EvaluationSerializer,
    EvaluationCreateSerializer
)
from apps.users.permissions import IsClient, IsAdmin


class EvaluationListCreateView(APIView):
    """
    GET  /api/evaluations/ → liste de toutes les évaluations
    POST /api/evaluations/ → créer une évaluation (CLIENT)
    """
    

    def get_permissions(self):
        """
        GET  → accessible à tous (pour voir les avis)
        POST → CLIENT uniquement
        """
        from rest_framework.permissions import AllowAny
        if self.request.method == 'POST':
            return [IsClient()]
        return [AllowAny()]
    





    def get(self, request):
        """
        Retourne la liste de toutes les évaluations.
        Les plus récentes en premier.
        """
        evaluations = Evaluation.objects.all().order_by('-date_creation')
        serializer  = EvaluationSerializer(evaluations, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def post(self, request):
        """
        Crée une nouvelle évaluation pour le CLIENT connecté.
        Vérifie toutes les règles métier via le serializer.
        """
        serializer = EvaluationCreateSerializer(
            data=request.data,
            context={'request': request}
        )

        if serializer.is_valid():
            evaluation = serializer.save()
            return Response({
                'message'   : 'Évaluation publiée avec succès.',
                'evaluation': EvaluationSerializer(evaluation).data
            }, status=status.HTTP_201_CREATED)

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class EvaluationTravailleurView(APIView):
    """
    GET /api/evaluations/travailleur/{travailleur_id}/
    Retourne toutes les évaluations d'un travailleur spécifique
    Utilisé pour afficher les avis sur la page du travailleur
    """

    permission_classes = []
    def get_permissions(self):
        from rest_framework.permissions import AllowAny
        return [AllowAny()]

    def get(self, request, travailleur_id):
        """
        Retourne les évaluations d'un travailleur,
        les plus récentes en premier.
        """
        evaluations = Evaluation.objects.filter(
            travailleur_id=travailleur_id
        ).order_by('-date_creation')

        serializer = EvaluationSerializer(evaluations, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)


class EvaluationDeleteView(APIView):
    """
    DELETE /api/evaluations/{id}/
    Supprime une évaluation (ADMIN uniquement — modération)
    """

    permission_classes = [IsAdmin]

    def delete(self, request, pk):
        """
        Supprime une évaluation jugée inappropriée.
        Accessible uniquement par ADMIN.
        """
        evaluation = get_object_or_404(Evaluation, id=pk)
        evaluation.delete()

        return Response({
            'message': 'Évaluation supprimée avec succès.'
        }, status=status.HTTP_200_OK)