# Enregistrement des modèles de l'application users dans l'administration
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from .models import User, Client, Agent, SuperAdmin

@admin.register(User)
class UserAdmin(BaseUserAdmin):
    # Colonnes affichées dans la liste des utilisateurs
    list_display  = ('username', 'email', 'phone', 'role', 'is_active')
    list_filter   = ('role', 'is_active')
    search_fields = ('username', 'email', 'phone')
    ordering      = ('username',)
    
    fieldsets = (
        (None,           {'fields': ('username', 'password')}),
        ('Informations', {'fields': ('email', 'phone', 'role')}),
        ('Permissions',  {'fields': ('is_active', 'is_staff', 'is_superuser')}),
    )

admin.site.register(Client)
admin.site.register(Agent)
admin.site.register(SuperAdmin)