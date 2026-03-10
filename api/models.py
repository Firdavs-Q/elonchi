from django.db import models

class Job(models.Model):
    status = models.CharField(max_length=100)
    ish_turi = models.CharField(max_length=200)
    oylik_min = models.IntegerField()
    oylik_max = models.IntegerField()
    valyuta = models.CharField(max_length=10, default="USD")
    manzil = models.CharField(max_length=255)
    telefon = models.CharField(max_length=20)
    description = models.TextField()

    def __str__(self):
        return self.ish_turi