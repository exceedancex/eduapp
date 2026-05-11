# High-School Education Management Portal

This repository contains a local fullstack prototype for a high-school education-management portal.

- Spring Boot backend with PostgreSQL by default
- H2 local profile for quick demo and testing
- Flutter client for web and Android
- Email/password login
- Four roles: `STUDENT`, `TEACHER`, `ADMIN`, `SUPER_ADMIN`

## Project structure

```text
backend/   Spring Boot 3 REST API and persistence layer
mobile/    Flutter app for web and Android
README.md  Local setup and run instructions
```

## What the app demonstrates

Student flow:
- log in with email and password
- see their class and current school-year subjects
- open subject details
- see every recorded grade and the final grade if entered

Teacher flow:
- log in
- see assigned class-subject pairs for the current school year
- open an assignment and see the student roster
- add ordinary grades
- create or update year-end final grades

Admin flow:
- log in
- create student and teacher accounts
- create school classes
- create subjects
- assign subjects to classes for a school year
- assign a teacher to each class-subject pair

Super-admin flow:
- log in
- list admin users
- list super-admin users
- create new admin or super-admin accounts

## Requirements

- Java 17+
- Maven or the ability to use the bundled backend run script
- PostgreSQL for the default profile
- Flutter SDK
- Android Studio or Android SDK if you want to run on an emulator

## Default PostgreSQL setup

Create the database before starting the backend with the default profile:

```sql
CREATE DATABASE eduportal;
```

Default backend connection settings:

- Database: `eduportal`
- Username: `postgres`
- Password: `postgres`
- URL: `jdbc:postgresql://localhost:5432/eduportal`

The schema is created/updated automatically through JPA on startup.

For script-based setup:

```powershell
cd backend
setup-postgres.cmd
```

That script tries to:

- locate `psql`
- start a local PostgreSQL Windows service if one is installed but stopped
- create the `eduportal` database if it does not exist yet

## Backend run options

PostgreSQL mode:

```powershell
cd backend
mvn spring-boot:run
```

Or use the bundled helper, which first makes sure the `eduportal` database exists and then starts the backend with the default PostgreSQL profile:

```powershell
cd backend
run-postgres.cmd
```

If `mvn` is not available on `PATH`, use the repository helper instead. It resolves Java and Maven from common Windows locations and starts the backend with H2:

```powershell
cd backend
run-local.cmd
```

The local profile launches Spring Boot with:

```text
--spring.profiles.active=local
```

Use that path for quick demos or smoke testing when PostgreSQL is not available.

## Flutter run options

Web:

```powershell
cd mobile
flutter pub get
flutter run -d chrome
```

Android emulator:

```powershell
cd mobile
flutter pub get
flutter run
```

Physical Android phone on the same network as your computer:

```powershell
cd mobile
flutter pub get
flutter run -d <device-id> --dart-define=API_BASE_URL=http://<your-host-ip>:8080
```

Base URLs are configured in `mobile/lib/config/app_config.dart`.

- Web uses `http://localhost:8080`
- Android emulator uses `http://10.0.2.2:8080`
- Any target can override the backend URL with `--dart-define=API_BASE_URL=...`

## Seeded demo users

All seeded accounts use the password `password`.

- `student@demo.hu` - Demo Student - `STUDENT`
- `teacher@demo.hu` - Demo Teacher - `TEACHER`
- `admin@demo.hu` - Demo Admin - `ADMIN`
- `superadmin@demo.hu` - Demo Super Admin - `SUPER_ADMIN`

Additional seeded students, classes, subjects, grades, and assignments are also created so teacher and admin flows have real demo data immediately after startup.

## Main backend endpoints

- `GET /api/health`
- `POST /api/auth/login`
- `GET /api/students/{studentId}/dashboard`
- `GET /api/teachers/{teacherId}/assignments`
- `GET /api/teachers/{teacherId}/assignments/{classSubjectId}`
- `POST /api/teachers/grades`
- `PUT /api/teachers/final-grades`
- `GET /api/admin/dashboard?adminId={id}`
- `POST /api/admin/users`
- `POST /api/admin/classes`
- `POST /api/admin/subjects`
- `POST /api/admin/class-subjects`
- `GET /api/super-admin/dashboard?actorId={id}`
- `POST /api/super-admin/users`

## Quick test

1. Start the backend in PostgreSQL mode or with `backend/run-local.cmd`.
2. Open `http://localhost:8080/api/health` and confirm the API responds.
3. Start the Flutter app.
4. Log in as `student@demo.hu` with password `password` and open subject details.
5. Log in as `teacher@demo.hu` with password `password` and enter a grade.
6. Log in as `admin@demo.hu` with password `password` and create a class, subject, or user.
7. Log in as `superadmin@demo.hu` with password `password` and create an admin or super-admin user.