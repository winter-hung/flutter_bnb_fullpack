# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This repository contains a Booking & Breakfast (BnB) application with a Flutter frontend and Flask backend. The application allows users to browse available BnB listings, make bookings, and manage their reservations.

## Commands

### Backend Setup and Execution

```bash
# Initialize Python virtual environment
cd backend/booking_api
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run the backend server
python src/main.py
```

The backend will run on http://127.0.0.1:5001 with API endpoints at /api/v1

### Frontend Setup and Execution

```bash
# Move to app directory
cd booking_app

# Install Flutter dependencies
flutter pub get

# Run on iOS
flutter run -d ios --dart-define=API_BASE=http://127.0.0.1:5001/api/v1

# Run on Android
flutter run -d android --dart-define=API_BASE=http://10.0.2.2:5001/api/v1

# Run on macOS
flutter run -d macos --dart-define=API_BASE=http://127.0.0.1:5001/api/v1

# Run on Web
flutter run -d chrome --dart-define=API_BASE=http://localhost:5001/api/v1
```

### Flutter Development Commands

```bash
# Check Flutter version
flutter --version

# Get packages
flutter pub get

# Run Flutter linter
flutter analyze

# Run tests
flutter test
```

## Architecture Overview

### Backend (Flask)

The backend is a Flask application with the following structure:

1. **Database Models**:
   - `User`: Authentication and user management
   - `Bnb`: BnB listings with details like name, location, price
   - `Booking`: Reservations linking users to BnBs with check-in/out dates

2. **API Endpoints**:
   - `/api/v1/auth/*`: Authentication endpoints (register, login, profile)
   - `/api/v1/bnbs`: BnB listing and filtering endpoints
   - `/api/v1/bookings`: Booking management endpoints

3. **Authentication**: JWT-based authentication with tokens that expire after a configurable time.

### Frontend (Flutter)

The Flutter app follows a Provider-based architecture:

1. **Providers**:
   - `AuthProvider`: Handles user authentication and token management

2. **Services**:
   - `Api`: Base HTTP client for API requests
   - `BnbService`: Service for BnB and booking related operations

3. **Screens**:
   - `HomeScreen`: Main screen showing available BnBs
   - `BnbDetailScreen`: Detailed view of a BnB with booking functionality
   - `MyBookingsScreen`: User's booking history

4. **Configuration**:
   - `app_config.dart`: Environment-specific configuration (API endpoints)

## Development Notes

- The backend uses SQLite by default but can be configured to use MySQL by setting the `DATABASE_URL` environment variable
- The app supports multiple platforms (iOS, Android, macOS, Web) with platform-specific API configurations
- Authentication tokens are handled via JWT with a default 60-minute expiration
- The backend includes a convenience endpoint for development: `/api/v1/auth/dev_one_tap` for quick authentication

## Database Structure

The application uses SQLAlchemy ORM with the following tables:
- `users`: User accounts with authentication information
- `bnbs`: BnB listings with details
- `bookings`: Reservations linking users to BnBs with dates and status