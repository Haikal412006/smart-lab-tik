# Smart Lab TIK

A web-based laboratory information and reservation system developed to help students and lecturers check laboratory availability and manage laboratory reservations at the Information Technology Building, Politeknik Negeri Lhokseumawe.

\<p align="center">   \<img src="app/web/logo-smartlab.png" alt="Smart Lab TIK Logo" width="180"> \</p>

\<p align="center">
&#x20; \*\*Flutter Web • Firebase Authentication • Cloud Firestore\*\*
\</p>

\<p align="center">
&#x20; \<a href="[https://smart-lab-tik-6f2a7.web.app/](https://smart-lab-tik-6f2a7.web.app/)">Live Demo\</a> •
&#x20; \<a href="[https://github.com/Haikal412006/smart-lab-tik](https://github.com/Haikal412006/smart-lab-tik)">Source Code\</a>
\</p>

---

## Overview

Smart Lab TIK is designed to make laboratory information and reservation processes easier to access. Users can view laboratory availability, submit reservation requests, and monitor their reservation status through a web application.

The application uses Firebase as its backend service, without requiring a separate server.

## Features

- **User Authentication** – Login based on user accounts and roles.
- **Laboratory Information** – View laboratory details and availability.
- **Reservation System** – Submit laboratory reservation requests.
- **Reservation Management** – Manage and review reservation requests.
- **Admin Approval** – Administrators can approve or reject reservations.
- **Schedule Information** – View laboratory usage schedules.
- **Reservation Validation** – Validate reservation times and prevent overlapping bookings.

## Technology Stack

| Technology              | Usage                       |
| ----------------------- | --------------------------- |
| Flutter                 | Web application development |
| Dart                    | Main programming language   |
| Firebase Authentication | User authentication         |
| Cloud Firestore         | Database                    |
| Firebase Hosting        | Application deployment      |
| Git & GitHub            | Version control             |

## Application Preview

Add screenshots of the application in this section.

Suggested screenshots:

- `screenshots/login.png` – Login page
- `screenshots/home.png` – Main dashboard
- `screenshots/laboratories.png` – Laboratory list
- `screenshots/reservation.png` – Reservation form
- `screenshots/admin.png` – Admin reservation management

Example:

```markdown
![Home Dashboard](screenshots/home.png)
```

## User Roles

| Role      | Access                                      |
| --------- | ------------------------------------------- |
| Mahasiswa | View laboratories and submit reservations   |
| Dosen     | View laboratory and reservation information |
| Admin     | Manage and review reservations              |

## Installation and Setup

### 1. Clone the Repository

```bash
git clone https://github.com/Haikal412006/smart-lab-tik.git
```

### 2. Open the Application Folder

```bash
cd smart-lab-tik/app
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

Configure your own Firebase project and add the required Firebase configuration files for Flutter Web.

Enable:

- Firebase Authentication
- Cloud Firestore

### 5. Run the Application

```bash
flutter run -d chrome
```

### 6. Build for Web

```bash
flutter build web
```

## Deployment

This project uses Firebase Hosting for web deployment.

```bash
firebase deploy --only hosting
```

## Live Application

**Try Smart Lab TIK:**

[https://smart-lab-tik-6f2a7.web.app/](https://smart-lab-tik-6f2a7.web.app/)

## Developer

**Haikal**

Computer Network Engineering Student

Interested in:

- Web Application Development
- Mobile Application Development
- Cloud Computing
- Network Technology

GitHub: [https://github.com/Haikal412006](https://github.com/Haikal412006)

---

\<p align="center">
&#x20; Developed as an academic project at Politeknik Negeri Lhokseumawe.
\</p>
