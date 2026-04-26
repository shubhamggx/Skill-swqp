from rest_framework import serializers
from django.contrib.auth import get_user_model
from .models import Profile, Connection

User = get_user_model()


class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=6)

    class Meta:
        model = User
        fields = ('id', 'username', 'email', 'password')

    def create(self, validated_data):
        user = User.objects.create_user(
            username=validated_data['username'],
            email=validated_data['email'],
            password=validated_data['password'],
        )
        Profile.objects.create(user=user)
        return user


class ProfileSerializer(serializers.ModelSerializer):
    class Meta:
        model = Profile
        fields = ('bio', 'avatar_url', 'location', 'created_at', 'updated_at')


class UserSerializer(serializers.ModelSerializer):
    profile = ProfileSerializer(read_only=True)
    offer_skills = serializers.SerializerMethodField()
    learn_skills = serializers.SerializerMethodField()

    class Meta:
        model = User
        fields = ('id', 'username', 'email', 'first_name', 'last_name', 'profile', 'offer_skills', 'learn_skills')

    def get_offer_skills(self, obj):
        from skills.serializers import UserSkillSerializer
        return UserSkillSerializer(obj.user_skills.filter(skill_type='offer'), many=True).data

    def get_learn_skills(self, obj):
        from skills.serializers import UserSkillSerializer
        return UserSkillSerializer(obj.user_skills.filter(skill_type='learn'), many=True).data


class UserUpdateSerializer(serializers.ModelSerializer):
    bio = serializers.CharField(required=False, allow_blank=True)
    avatar_url = serializers.URLField(required=False, allow_blank=True)
    location = serializers.CharField(required=False, allow_blank=True)

    class Meta:
        model = User
        fields = ('username', 'first_name', 'last_name', 'bio', 'avatar_url', 'location')

    def update(self, instance, validated_data):
        bio = validated_data.pop('bio', None)
        avatar_url = validated_data.pop('avatar_url', None)
        location = validated_data.pop('location', None)

        for attr, value in validated_data.items():
            setattr(instance, attr, value)
        instance.save()

        profile, _ = Profile.objects.get_or_create(user=instance)
        if bio is not None:
            profile.bio = bio
        if avatar_url is not None:
            profile.avatar_url = avatar_url
        if location is not None:
            profile.location = location
        profile.save()
        return instance


class ConnectionSerializer(serializers.ModelSerializer):
    from_user = UserSerializer(read_only=True)
    to_user = UserSerializer(read_only=True)

    class Meta:
        model = Connection
        fields = ('id', 'from_user', 'to_user', 'status', 'created_at')
