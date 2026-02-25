# PsicoAgenda V2

Sistema de agendamiento de citas online para psicólogos y profesionales de salud mental.

## Stack

- **Backend:** Ruby on Rails 7.1, PostgreSQL, Sidekiq + Redis
- **Frontend:** Tailwind CSS, Hotwire (Turbo + Stimulus), Importmap
- **Auth:** Devise + OmniAuth (Google OAuth2)
- **Calendar:** Google Calendar API
- **Deploy:** Railway

## Setup local

```bash
# Clonar
git clone <repo-url>
cd psicoagendaV2

# Instalar dependencias
bundle install

# Crear base de datos
bin/rails db:create db:migrate db:seed

# Ejecutar servidor
bin/dev
```

## Variables de entorno

Copia `.env.example` a `.env` y configura los valores.

## Credenciales de demo

| Rol | Email | Password |
|-----|-------|----------|
| Admin | admin@psicoagenda.cl | password123 |
| Profesional | psicologa@psicoagenda.cl | password123 |
| Paciente | paciente@demo.cl | password123 |

## Features

- ✅ Sistema multi-rol (Admin, Profesional, Paciente)
- ✅ Gestión de servicios y horarios
- ✅ Booking público con selección de slots
- ✅ Flujo de confirmación de citas
- ✅ Notificaciones por email y en la app
- ✅ Sincronización con Google Calendar
- ✅ Panel de administración
- ✅ Diseño responsive con Tailwind CSS
- ✅ Deploy en Railway

## Deploy a Railway

1. Crea un nuevo proyecto en [Railway](https://railway.app)
2. Agrega un servicio PostgreSQL
3. Agrega un servicio Redis (para Sidekiq)
4. Conecta tu repo de GitHub
5. Configura las variables de entorno desde `.env.example`
6. Railway detectará automáticamente el `Procfile` y desplegará
