from django.urls import path
from .views import SkillListView, AddSkillView, RemoveSkillView, MySkillsView, MatchView

urlpatterns = [
    path('skills/', SkillListView.as_view(), name='skill-list'),
    path('add-skill/', AddSkillView.as_view(), name='add-skill'),
    path('remove-skill/<int:pk>/', RemoveSkillView.as_view(), name='remove-skill'),
    path('my-skills/', MySkillsView.as_view(), name='my-skills'),
    path('matches/', MatchView.as_view(), name='matches'),
]
