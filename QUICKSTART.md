# QUICK START GUIDE
# Student Research Management System

## Setup Instructions

### 1. Backend Setup (Laravel)

```bash
# Navigate to backend directory
cd backend

# Install dependencies
composer install

# Copy environment file
copy .env.example .env

# Generate application key
php artisan key:generate

# Configure database in .env file
# DB_DATABASE=research_management
# DB_USERNAME=root
# DB_PASSWORD=your_password

# Create database
mysql -u root -p
CREATE DATABASE research_management;
exit;

# Run migrations
php artisan migrate

# Optional: Import seed data
mysql -u root -p research_management < ../database/schema.sql

# Create storage link
php artisan storage:link

# Start server
php artisan serve
# Backend runs on: http://localhost:8000
```

### 2. Frontend Setup (Vue.js)

```bash
# Navigate to frontend directory
cd frontend

# Install dependencies
npm install

# Start development server
npm run dev
# Frontend runs on: http://localhost:3000
```

### 3. Login

Visit http://localhost:3000/login

**Demo Accounts:**
- Admin: admin@research.edu / admin123
- Mentor: maria.santos@research.edu / mentor123
- Student: juan.delacruz@student.edu / student123

## Common Commands

### Backend
```bash
# Clear cache
php artisan cache:clear
php artisan config:clear
php artisan route:clear

# Create new migration
php artisan make:migration create_table_name

# Create new controller
php artisan make:controller ControllerName
```

### Frontend
```bash
# Build for production
npm run build

# Preview production build
npm run preview
```

## Troubleshooting

### Backend Issues
1. **Application key error**: Run `php artisan key:generate`
2. **Database connection error**: Check .env credentials
3. **Storage error**: Run `php artisan storage:link`

### Frontend Issues
1. **API connection error**: Ensure backend is running
2. **Module not found**: Delete node_modules and run `npm install`

## Project Structure

```
FINALS_ACT/
├── backend/          # Laravel API
├── frontend/         # Vue.js UI
├── database/         # SQL Schema
└── README.md         # Full Documentation
```

For complete documentation, see README.md
