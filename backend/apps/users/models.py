# ============================================================
# models.py — Application 'users'
# Représente la table 'users' et les sous-tables de rôles
# dans la base de données MySQL
# ============================================================

from django.contrib.auth.models import AbstractBaseUser, BaseUserManager, PermissionsMixin
from django.db import models


class UserManager(BaseUserManager):
    """
    Gestionnaire personnalisé pour la création des utilisateurs.
    Nécessaire car on a remplacé le modèle User par défaut de Django.
    """

    def create_user(self, username, password=None, **extra_fields):
        # Vérification que le nom d'utilisateur est bien fourni
        if not username:
            raise ValueError("Le nom d'utilisateur est obligatoire")
        user = self.model(username=username, **extra_fields)
        # set_password() hache automatiquement le mot de passe
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_superuser(self, username, password=None, **extra_fields):
        # Le super-utilisateur a tous les droits
        extra_fields.setdefault('is_staff', True)
        extra_fields.setdefault('is_superuser', True)
        extra_fields.setdefault('role', 'ADMIN')
        return self.create_user(username, password, **extra_fields)


class User(AbstractBaseUser, PermissionsMixin):
    """
    Modèle principal — correspond à la table 'users' dans MySQL.
    On utilise AbstractBaseUser pour personnaliser complètement l'authentification.
    
    Champs MySQL : id, username, password, phone, email, role
    Champs Django supplémentaires : is_active, is_staff (requis par Django)
    """

    ROLE_CHOICES = [
        ('CLIENT', 'Client'),
        ('AGENT', 'Agent'),
        ('ADMIN', 'Administrateur'),
    ]

    # Champs qui correspondent exactement à la table MySQL 'users'
    username = models.CharField(max_length=50, unique=True)
    phone    = models.CharField(max_length=20, blank=True, null=True)
    email    = models.EmailField(max_length=100, unique=True, blank=True, null=True)
    role     = models.CharField(max_length=10, choices=ROLE_CHOICES)

    # Champs internes Django — ne sont PAS dans MySQL mais requis par le framework
    is_active = models.BooleanField(default=True)
    is_staff  = models.BooleanField(default=False)

    objects = UserManager()

    # Django utilisera 'username' pour l'authentification
    USERNAME_FIELD  = 'username'
    REQUIRED_FIELDS = []

    class Meta:
        # Nom exact de la table dans MySQL — Django n'en créera pas une nouvelle
        db_table = 'users'

    def __str__(self):
        return f"{self.username} ({self.role})"


class Client(models.Model):
    """
    Correspond à la table 'clients' dans MySQL.
    Structure MySQL : id INT PRIMARY KEY, FK vers users(id)
    Relation : un Client est toujours un User avec role='CLIENT'
    """

    # primary_key=True → id est à la fois PK et FK vers users
    user = models.OneToOneField(
        User,
        on_delete=models.CASCADE,
        primary_key=True,
        related_name='client_profile',
        db_column='id'  # nom exact de la colonne dans MySQL
    )

    class Meta:
        db_table = 'clients'

    def __str__(self):
        return f"Client: {self.user.username}"


class Agent(models.Model):
    """
    Correspond à la table 'agents' dans MySQL.
    Structure MySQL : id INT PRIMARY KEY, FK vers users(id)
    Relation : un Agent est toujours un User avec role='AGENT'
    """

    user = models.OneToOneField(
        User,
        on_delete=models.CASCADE,
        primary_key=True,
        related_name='agent_profile',
        db_column='id'
    )

    class Meta:
        db_table = 'agents'

    def __str__(self):
        return f"Agent: {self.user.username}"


class SuperAdmin(models.Model):
    """
    Correspond à la table 'super_admins' dans MySQL.
    Structure MySQL : id INT PRIMARY KEY, FK vers users(id)
    Relation : un SuperAdmin est toujours un User avec role='ADMIN'
    """

    user = models.OneToOneField(
        User,
        on_delete=models.CASCADE,
        primary_key=True,
        related_name='superadmin_profile',
        db_column='id'
    )

    class Meta:
        db_table = 'super_admins'

    def __str__(self):
        return f"SuperAdmin: {self.user.username}"