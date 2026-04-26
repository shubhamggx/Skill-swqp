from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from .views import (
    RegisterView, LoginView, LogoutView, ProfileView,
    UserListView, UserDetailView,
    SendConnectionView, RespondConnectionView, MyConnectionsView,
)

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('login/', LoginView.as_view(), name='login'),
    path('logout/', LogoutView.as_view(), name='logout'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('profile/', ProfileView.as_view(), name='profile'),
    path('users/', UserListView.as_view(), name='user-list'),
    path('users/<int:pk>/', UserDetailView.as_view(), name='user-detail'),
    path('connect/<int:user_id>/', SendConnectionView.as_view(), name='send-connection'),
    path('connections/', MyConnectionsView.as_view(), name='connections'),
    path('connections/<int:pk>/respond/', RespondConnectionView.as_view(), name='respond-connection'),
]
