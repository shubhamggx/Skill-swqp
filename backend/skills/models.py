from django.db import models
from django.conf import settings


class Skill(models.Model):
    """Global skill catalogue."""
    name = models.CharField(max_length=100, unique=True)
    slug = models.SlugField(unique=True)
    category = models.CharField(max_length=60, blank=True, default='General')
    icon = models.CharField(max_length=10, blank=True, default='🔧')

    class Meta:
        ordering = ['name']

    def __str__(self):
        return self.name


class UserSkill(models.Model):
    """Relationship between a user and a skill with type: offer or learn."""
    SKILL_TYPE_CHOICES = [
        ('offer', 'Offering'),
        ('learn', 'Learning'),
    ]
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='user_skills'
    )
    skill = models.ForeignKey(Skill, on_delete=models.CASCADE, related_name='user_skills')
    skill_type = models.CharField(max_length=5, choices=SKILL_TYPE_CHOICES)
    level = models.CharField(
        max_length=20,
        choices=[('beginner', 'Beginner'), ('intermediate', 'Intermediate'), ('advanced', 'Advanced')],
        default='intermediate',
        blank=True,
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('user', 'skill', 'skill_type')

    def __str__(self):
        return f"{self.user.email} — {self.skill.name} ({self.skill_type})"
