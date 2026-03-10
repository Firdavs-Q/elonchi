from rest_framework import serializers
from .models import Job

class JobSerializer(serializers.ModelSerializer):
    class Meta:
        model = Job
        fields = '__all__'

from rest_framework.serializers import ModelSerializer
from .models import Job


class PostSerializer(ModelSerializer):
    class Meta:
        model = Job
        fields = ["id","status","ish_turi","oylik_min","oylik_max","valyuta","manzil","telefon","description"]
        
