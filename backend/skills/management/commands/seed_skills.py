from django.core.management.base import BaseCommand
from django.utils.text import slugify
from skills.models import Skill

SKILLS = [
    # Programming
    ('Python', 'Programming', '🐍'),
    ('JavaScript', 'Programming', '🟨'),
    ('TypeScript', 'Programming', '🔷'),
    ('Flutter / Dart', 'Programming', '💙'),
    ('React', 'Programming', '⚛️'),
    ('Django', 'Programming', '🎸'),
    ('Node.js', 'Programming', '🟩'),
    ('Java', 'Programming', '☕'),
    ('Kotlin', 'Programming', '🟣'),
    ('Swift', 'Programming', '🍎'),
    ('C++', 'Programming', '⚙️'),
    ('Rust', 'Programming', '🦀'),
    # Data & AI
    ('Machine Learning', 'Data & AI', '🤖'),
    ('Data Science', 'Data & AI', '📊'),
    ('SQL', 'Data & AI', '🗄️'),
    ('Tableau', 'Data & AI', '📈'),
    # Design
    ('UI/UX Design', 'Design', '🎨'),
    ('Figma', 'Design', '🖼️'),
    ('Graphic Design', 'Design', '✏️'),
    ('Video Editing', 'Design', '🎬'),
    # Soft Skills & Other
    ('Public Speaking', 'Soft Skills', '🎤'),
    ('Creative Writing', 'Soft Skills', '📝'),
    ('Project Management', 'Soft Skills', '📋'),
    ('Digital Marketing', 'Marketing', '📣'),
    ('SEO', 'Marketing', '🔍'),
    ('Photography', 'Creative', '📷'),
    ('Music Production', 'Creative', '🎵'),
    ('Spanish', 'Languages', '🇪🇸'),
    ('French', 'Languages', '🇫🇷'),
    ('Japanese', 'Languages', '🇯🇵'),
]


class Command(BaseCommand):
    help = 'Seed the database with initial skills'

    def handle(self, *args, **options):
        created_count = 0
        for name, category, icon in SKILLS:
            skill, created = Skill.objects.get_or_create(
                slug=slugify(name),
                defaults={'name': name, 'category': category, 'icon': icon}
            )
            if created:
                created_count += 1
                self.stdout.write(self.style.SUCCESS(f'  ✓ Created: {name}'))
            else:
                self.stdout.write(f'  – Exists: {name}')

        self.stdout.write(self.style.SUCCESS(
            f'\nDone! {created_count} new skills created, {len(SKILLS) - created_count} already existed.'
        ))
