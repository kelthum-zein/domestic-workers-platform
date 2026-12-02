<div align="center">

# 🏠 Khidmatak — Domestic Workers Platform

**A full-stack platform connecting households with trusted domestic workers in Mauritania.**

![Django](https://img.shields.io/badge/Django-REST_Framework-092E20?logo=django&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8-4479A1?logo=mysql&logoColor=white)
![Auth](https://img.shields.io/badge/Auth-JWT-000000?logo=jsonwebtokens&logoColor=white)

</div>

---

## 📖 About the Project

**Khidmatak (خدمتك)** is a matchmaking platform that simplifies how households find, book, and pay domestic workers. Finding reliable household help usually relies on word of mouth, with no verification, no structured booking, and no traceability. Khidmatak replaces this with a secure, centralized system.

It was developed as an end-of-studies project (PFE) for the Licence in Information Systems Management at **ISCAE Nouakchott**.

### 🎯 Goals

- Make it easy for clients to find and book domestic workers.
- Give domestic workers a visible, professional channel to offer their services.
- Secure accounts and transactions with phone verification and modern authentication.
- Give administrators a back-office to supervise users, reservations, and payments.

### 👥 Target Users

| Role | Description |
|------|-------------|
| **Clients** | Households looking for domestic help (browse, reserve, pay). |
| **Domestic workers** | Professionals offering services and managing their reservations. |
| **Administrators** | Staff supervising the platform through the web back-office. |

---

## ✨ Key Features

- 🔐 **Secure authentication** — JWT for the mobile API, Django sessions with CSRF protection for the web back-office.
- 📱 **Phone verification** — One-time passwords (OTP) delivered by SMS through the Chinguisoft gateway.
- 🔑 **Password security** — PBKDF2 password hashing.
- 📅 **Reservation management** — Clients book workers and follow the status of their reservations.
- 💳 **Payment tracking** — One payment per reservation, enforced by the system.
- 🖥️ **Admin back-office** — Web interface (Django Templates) to manage the platform.
- 📲 **Cross-platform mobile app** — Flutter application consuming the REST API.

---

## 🛠️ Tech Stack

| Layer | Technologies |
|-------|--------------|
| **Backend** | Python, Django, Django REST Framework |
| **Frontend (web)** | Django Templates, HTML/CSS, static assets |
| **Mobile** | Flutter, Dart |
| **Database** | MySQL 8 |
| **Authentication** | JWT (API), Django sessions + CSRF (back-office), OTP via SMS |
| **Security & config** | PBKDF2 hashing, `python-decouple`, `.env` for secrets |
| **SMS gateway** | Chinguisoft |

---

## 📂 Project Structure

```
domestic-workers-platform/
├── backend/             # Django project: REST API, business logic, models, settings
├── frontend/            # Web back-office: templates and static files
├── khidmtk_flutter/     # Flutter mobile application
├── .gitignore           # Excludes .env, virtual envs, local DBs, build artifacts, caches
└── README.md
```

| Folder | Purpose |
|--------|---------|
| `backend/` | Django + DRF + MySQL. Exposes the REST API used by the mobile app and serves the back-office. Configuration and secrets are loaded through `python-decouple` from a local `.env` file. |
| `frontend/` | Web interfaces: HTML templates and static files (CSS, JS, images) for the administration back-office. |
| `khidmtk_flutter/` | Mobile application for clients and workers, built with Flutter and connected to the backend API. |

---

## 🚀 Getting Started

### Prerequisites

- Python 3.10+
- MySQL 8
- Flutter SDK (stable channel) and Android Studio / an Android device
- Git

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/domestic-workers-platform.git
cd domestic-workers-platform
```

### 2. Backend setup

```bash
cd backend

# Create and activate a virtual environment
python -m venv venv
source venv/bin/activate        # Linux / macOS
venv\Scripts\activate           # Windows

# Install dependencies
pip install -r requirements.txt
```

**Create the MySQL database:**

```sql
CREATE DATABASE khidmatak CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

**Configure environment variables.** Create a `.env` file inside `backend/` (it is ignored by Git and must never be committed):

```env
SECRET_KEY=your-django-secret-key
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1

DB_NAME=khidmatak
DB_USER=your_mysql_user
DB_PASSWORD=your_mysql_password
DB_HOST=127.0.0.1
DB_PORT=3306

# SMS / OTP gateway (Chinguisoft)
SMS_API_KEY=your-sms-gateway-key
```

> ⚠️ Use your own local values. Never commit real keys, passwords, or tokens.

**Apply migrations and run the server:**

```bash
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver 0.0.0.0:8000
```

The API is now available at `http://127.0.0.1:8000/`.

### 3. Mobile app setup (Flutter)

```bash
cd khidmtk_flutter
flutter pub get
flutter run
```

Point the app to your backend by setting the API base URL in the app's configuration:

- **Android emulator:** `http://10.0.2.2:8000`
- **Physical device:** `http://<your-computer-LAN-IP>:8000` (the phone and the computer must be on the same network, and the IP must be listed in `ALLOWED_HOSTS`)

---

## 🔒 Security Notes

- Secrets are loaded from `.env` through `python-decouple` and excluded from version control.
- Passwords are hashed with PBKDF2.
- The API is protected by JWT; the back-office uses Django sessions with CSRF protection.
- Phone numbers are verified through OTP before account activation.

---

## 🎓 Academic Context

Final-year project (PFE) — Licence in Information Systems Management, **ISCAE Nouakchott**, Mauritania.

---

## 🌍 Résumé en français

**Khidmatak** est une plateforme de mise en relation entre ménages et employés de maison. Elle comprend une API REST (Django REST Framework, MySQL 8), un back-office web (Django Templates) et une application mobile Flutter. La sécurité repose sur JWT, sessions Django/CSRF, OTP par SMS (Chinguisoft) et hachage PBKDF2. Projet de fin d'études réalisé à l'ISCAE Nouakchott.

## 🌍 ملخص بالعربية

**خدمتك** منصة تربط الأسر بالعاملات والعمال المنزليين بطريقة آمنة ومنظمة. تتكون من واجهة برمجية (Django REST Framework) مع قاعدة بيانات MySQL، ولوحة إدارة ويب، وتطبيق جوال بـ Flutter. تعتمد على مصادقة JWT ورمز تحقق OTP عبر الرسائل القصيرة. مشروع تخرج من المدرسة العليا للتجارة وإدارة المؤسسات ISCAE نواكشوط.

