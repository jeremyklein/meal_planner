# Meal Planner Django Backend

Django REST Framework backend for the Meal Planner Flutter app.

## Quick Start with Docker

The easiest way to run the backend is with Docker:

```bash
# Navigate to backend directory
cd backend

# Start the services
docker-compose up --build
```

That's it! The API will be available at http://localhost:8000/api/

Default admin credentials: `admin` / `admin123`

## Documentation

- **[DOCKER_SETUP.md](DOCKER_SETUP.md)** - Complete Docker setup guide (recommended)
- **[DJANGO_SETUP.md](DJANGO_SETUP.md)** - Manual Django setup (without Docker)

## API Endpoints

### Authentication
- `POST /api/auth/register/` - Register new user
- `POST /api/auth/login/` - Login and get token

### Resources
- `GET/POST /api/recipes/` - List/Create recipes
- `GET/PUT/DELETE /api/recipes/{id}/` - Retrieve/Update/Delete recipe
- `GET/POST /api/meal-plans/` - List/Create meal plans
- `GET/PUT/DELETE /api/meal-plans/{id}/` - Retrieve/Update/Delete meal plan

### Admin Panel
- `/admin/` - Django admin interface

## Tech Stack

- Django 5.0
- Django REST Framework 3.14
- PostgreSQL 16 (Docker)
- Token Authentication
- CORS enabled for Flutter app

## Connect Flutter App

Update the Flutter app's API URL in `lib/core/api/api_config.dart`:

```dart
static const String baseUrl = 'http://localhost:8000';
```

For physical iOS devices, use your computer's local IP address instead.

## Development

### View logs:
```bash
docker-compose logs -f
```

### Access Django shell:
```bash
docker-compose exec web python manage.py shell
```

### Create superuser:
```bash
docker-compose exec web python manage.py createsuperuser
```

### Run migrations:
```bash
docker-compose exec web python manage.py migrate
```

## Database

The PostgreSQL database runs in a Docker container. Data is persisted in a Docker volume.

To reset the database:
```bash
docker-compose down -v
docker-compose up --build
```

## Production

For production deployment, update:
- `DEBUG=False` in .env
- Set secure `SECRET_KEY`
- Configure `ALLOWED_HOSTS`
- Update `CORS_ALLOWED_ORIGINS`
- Use HTTPS/SSL with reverse proxy

## License

MIT
