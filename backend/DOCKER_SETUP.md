# Django Backend - Docker Setup Guide

This guide will help you run the Django backend using Docker and Docker Compose.

## Prerequisites

- Docker Desktop installed ([Download here](https://www.docker.com/products/docker-desktop))
- Docker Compose (included with Docker Desktop)

## Quick Start

1. **Navigate to the backend directory:**
   ```bash
   cd backend
   ```

2. **Copy the environment file (optional):**
   ```bash
   cp .env.example .env
   # Edit .env if you need to change any settings
   ```

3. **Build and start the containers:**
   ```bash
   docker-compose up --build
   ```

4. **Access the application:**
   - API: http://localhost:8000/api/
   - Admin: http://localhost:8000/admin/
   - Default admin credentials: `admin` / `admin123`

That's it! The backend is now running with PostgreSQL.

## What's Running?

Docker Compose starts two services:

1. **db** (PostgreSQL 16)
   - Database: `meal_planner`
   - User: `meal_planner_user`
   - Password: `meal_planner_pass`
   - Port: 5432

2. **web** (Django App)
   - Runs on port 8000
   - Auto-migrates database on startup
   - Creates admin user if not exists
   - Serves API endpoints

## Detailed Commands

### Start the services:
```bash
# Start in foreground (see logs)
docker-compose up

# Start in background (detached mode)
docker-compose up -d

# Rebuild and start
docker-compose up --build
```

### Stop the services:
```bash
# Stop services
docker-compose down

# Stop and remove volumes (deletes database data)
docker-compose down -v
```

### View logs:
```bash
# All services
docker-compose logs

# Follow logs (real-time)
docker-compose logs -f

# Specific service
docker-compose logs web
docker-compose logs db
```

### Execute commands in containers:
```bash
# Django shell
docker-compose exec web python manage.py shell

# Create superuser
docker-compose exec web python manage.py createsuperuser

# Run migrations
docker-compose exec web python manage.py migrate

# Any Django management command
docker-compose exec web python manage.py <command>

# Access container bash
docker-compose exec web bash
```

## Project Structure Setup

Before running Docker, you need to create the Django project structure. You have two options:

### Option A: Create from Scratch

1. **Create the project structure:**
   ```bash
   # Inside the backend directory
   mkdir -p meal_planner/meal_planner api
   ```

2. **Create meal_planner/manage.py:**
   ```python
   #!/usr/bin/env python
   import os
   import sys

   if __name__ == '__main__':
       os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'meal_planner.settings')
       try:
           from django.core.management import execute_from_command_line
       except ImportError as exc:
           raise ImportError(
               "Couldn't import Django. Are you sure it's installed?"
           ) from exc
       execute_from_command_line(sys.argv)
   ```

3. **Follow the full setup instructions in DJANGO_SETUP.md** to create:
   - `meal_planner/settings.py`
   - `meal_planner/urls.py`
   - `meal_planner/wsgi.py`
   - `api/models.py`
   - `api/serializers.py`
   - `api/views.py`
   - `api/urls.py`
   - `api/admin.py`

### Option B: Use Django Initialization Script

1. **Start a temporary container to create the project:**
   ```bash
   docker run --rm -v $(pwd):/app -w /app python:3.11-slim bash -c \
     "pip install django djangorestframework && \
      django-admin startproject meal_planner . && \
      python manage.py startapp api"
   ```

2. **Then follow DJANGO_SETUP.md** to configure the files.

## Environment Variables

The docker-compose.yml includes default environment variables. To customize:

1. **Create a `.env` file:**
   ```bash
   cp .env.example .env
   ```

2. **Edit `.env` with your settings:**
   ```env
   DEBUG=True
   SECRET_KEY=your-unique-secret-key-here
   ALLOWED_HOSTS=localhost,127.0.0.1,0.0.0.0
   DATABASE_URL=postgresql://meal_planner_user:meal_planner_pass@db:5432/meal_planner
   ```

3. **Update docker-compose.yml** to use the .env file:
   ```yaml
   web:
     env_file:
       - .env
   ```

## Connecting Flutter App to Docker Backend

### For iOS Simulator or Android Emulator:
```dart
// lib/core/api/api_config.dart
static const String baseUrl = 'http://localhost:8000';
```

### For Physical iOS Device:
1. Find your computer's local IP address:
   ```bash
   # macOS/Linux
   ifconfig | grep "inet "

   # Windows
   ipconfig
   ```

2. Update Flutter config:
   ```dart
   static const String baseUrl = 'http://YOUR_LOCAL_IP:8000';
   // Example: 'http://192.168.1.100:8000'
   ```

3. Update CORS in docker-compose.yml:
   ```yaml
   environment:
     - CORS_ALLOWED_ORIGINS=http://localhost:3000,http://YOUR_LOCAL_IP:3000
   ```

## Database Management

### Access PostgreSQL directly:
```bash
docker-compose exec db psql -U meal_planner_user -d meal_planner
```

### Common PostgreSQL commands:
```sql
-- List tables
\dt

-- Describe table
\d api_recipe

-- View data
SELECT * FROM api_recipe;

-- Exit
\q
```

### Backup database:
```bash
docker-compose exec db pg_dump -U meal_planner_user meal_planner > backup.sql
```

### Restore database:
```bash
docker-compose exec -T db psql -U meal_planner_user meal_planner < backup.sql
```

## Troubleshooting

### Port already in use:
If port 8000 or 5432 is already in use, edit docker-compose.yml:
```yaml
ports:
  - "8001:8000"  # Use different host port
```

### Database connection errors:
1. Wait for database to be ready (check logs: `docker-compose logs db`)
2. Restart services: `docker-compose restart`

### Reset everything:
```bash
# Stop and remove all containers, networks, and volumes
docker-compose down -v

# Rebuild from scratch
docker-compose up --build
```

### View container status:
```bash
docker-compose ps
```

## Production Deployment

For production:

1. **Change DEBUG to False** in .env
2. **Set a secure SECRET_KEY**
3. **Configure ALLOWED_HOSTS** with your domain
4. **Update CORS_ALLOWED_ORIGINS** with your app's URLs
5. **Use environment-specific docker-compose files:**
   ```bash
   docker-compose -f docker-compose.prod.yml up -d
   ```
6. **Use a reverse proxy** (nginx) for SSL/HTTPS
7. **Use PostgreSQL backups** regularly

## API Endpoints

Once running, your API will be available at:

- **Auth:**
  - Register: `POST http://localhost:8000/api/auth/register/`
  - Login: `POST http://localhost:8000/api/auth/login/`

- **Resources:**
  - Recipes: `http://localhost:8000/api/recipes/`
  - Meal Plans: `http://localhost:8000/api/meal-plans/`

- **Admin:**
  - Admin panel: `http://localhost:8000/admin/`
  - Username: `admin`
  - Password: `admin123` (change this!)

## Testing the API

### Using curl:
```bash
# Register a new user
curl -X POST http://localhost:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{"username": "testuser", "password": "testpass123", "email": "test@example.com"}'

# Login and get token
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{"username": "testuser", "password": "testpass123"}'

# Create a recipe (use token from login)
curl -X POST http://localhost:8000/api/recipes/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Token YOUR_TOKEN_HERE" \
  -d '{
    "name": "Pasta",
    "description": "Simple pasta",
    "ingredients": "2 cups|flour|||1 cup|water",
    "instructions": "Mix|||Cook|||Serve",
    "prep_time_minutes": 10,
    "cook_time_minutes": 15,
    "servings": 4
  }'
```

## Next Steps

1. Start the Docker containers: `docker-compose up`
2. Test the API endpoints with curl or Postman
3. Update your Flutter app's API URL in `lib/core/api/api_config.dart`
4. Run your Flutter app and test the sync functionality
5. Check the Django admin panel to see synced data

## Additional Resources

- [Django Documentation](https://docs.djangoproject.com/)
- [Django REST Framework](https://www.django-rest-framework.org/)
- [Docker Documentation](https://docs.docker.com/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
