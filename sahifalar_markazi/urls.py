from django.urls import path
from .views import MainPage

urlpatterns = [
    path('', MainPage, name='mainpage'),
]
