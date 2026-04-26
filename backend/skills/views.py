from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from django.contrib.auth import get_user_model
from .models import Skill, UserSkill
from .serializers import SkillSerializer, UserSkillSerializer
from users.serializers import UserSerializer

User = get_user_model()


class SkillListView(generics.ListAPIView):
    """GET /api/skills/ — list all available skills in the catalogue."""
    permission_classes = [permissions.IsAuthenticated]
    serializer_class = SkillSerializer
    queryset = Skill.objects.all()


class AddSkillView(APIView):
    """POST /api/add-skill/ — attach a skill to the current user."""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        serializer = UserSkillSerializer(data=request.data)
        if serializer.is_valid():
            # Prevent duplicate
            skill = serializer.validated_data['skill']
            skill_type = serializer.validated_data['skill_type']
            level = serializer.validated_data.get('level', 'intermediate')

            user_skill, created = UserSkill.objects.get_or_create(
                user=request.user,
                skill=skill,
                skill_type=skill_type,
                defaults={'level': level}
            )
            if not created:
                return Response({'message': 'Skill already added.'}, status=status.HTTP_200_OK)
            return Response(UserSkillSerializer(user_skill).data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class RemoveSkillView(APIView):
    """DELETE /api/remove-skill/<id>/ — remove a user skill."""
    permission_classes = [permissions.IsAuthenticated]

    def delete(self, request, pk):
        try:
            user_skill = UserSkill.objects.get(id=pk, user=request.user)
            user_skill.delete()
            return Response({'message': 'Skill removed.'}, status=status.HTTP_204_NO_CONTENT)
        except UserSkill.DoesNotExist:
            return Response({'error': 'Skill not found.'}, status=status.HTTP_404_NOT_FOUND)


class MySkillsView(generics.ListAPIView):
    """GET /api/my-skills/ — list all skills for current user."""
    permission_classes = [permissions.IsAuthenticated]
    serializer_class = UserSkillSerializer

    def get_queryset(self):
        return UserSkill.objects.filter(user=self.request.user).select_related('skill')


class MatchView(APIView):
    """
    GET /api/matches/ — core matching algorithm.

    Logic:
    1. Get skills the current user wants to LEARN
    2. Find other users who OFFER those skills
    3. Also score mutual matches (where the other user wants to learn
       something the current user offers)
    """
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        me = request.user

        # Skills I want to learn
        my_learn_skill_ids = set(
            UserSkill.objects.filter(user=me, skill_type='learn')
            .values_list('skill_id', flat=True)
        )

        # Skills I offer
        my_offer_skill_ids = set(
            UserSkill.objects.filter(user=me, skill_type='offer')
            .values_list('skill_id', flat=True)
        )

        if not my_learn_skill_ids and not my_offer_skill_ids:
            return Response({
                'message': 'Add skills you want to learn or offer to see matches.',
                'matches': []
            })

        # Find users who offer at least one skill I want to learn
        matching_user_ids = set(
            UserSkill.objects.filter(
                skill_id__in=my_learn_skill_ids,
                skill_type='offer'
            ).exclude(user=me).values_list('user_id', flat=True)
        )

        # Also include users who want to learn what I offer (reverse match)
        reverse_match_ids = set(
            UserSkill.objects.filter(
                skill_id__in=my_offer_skill_ids,
                skill_type='learn'
            ).exclude(user=me).values_list('user_id', flat=True)
        )

        all_match_ids = matching_user_ids | reverse_match_ids

        matched_users = User.objects.filter(id__in=all_match_ids).select_related('profile')

        results = []
        for user in matched_users:
            user_data = UserSerializer(user, context={'request': request}).data

            # Calculate match score
            user_offer_ids = set(
                UserSkill.objects.filter(user=user, skill_type='offer')
                .values_list('skill_id', flat=True)
            )
            user_learn_ids = set(
                UserSkill.objects.filter(user=user, skill_type='learn')
                .values_list('skill_id', flat=True)
            )

            they_can_teach_me = my_learn_skill_ids & user_offer_ids
            i_can_teach_them = my_offer_skill_ids & user_learn_ids
            is_mutual = bool(they_can_teach_me and i_can_teach_them)
            score = len(they_can_teach_me) + len(i_can_teach_them)

            # Get matching skill names
            teach_me_skills = Skill.objects.filter(id__in=they_can_teach_me)
            teach_them_skills = Skill.objects.filter(id__in=i_can_teach_them)

            results.append({
                'user': user_data,
                'match_score': score,
                'is_mutual': is_mutual,
                'they_can_teach_you': SkillSerializer(teach_me_skills, many=True).data,
                'you_can_teach_them': SkillSerializer(teach_them_skills, many=True).data,
            })

        # Sort by score descending (best matches first)
        results.sort(key=lambda x: x['match_score'], reverse=True)

        return Response({'matches': results, 'total': len(results)})
