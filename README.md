# Smart Lab TIK

### Laboratory Information & Reservation System

A web-based application for laboratory information and reservation management at Politeknik Negeri Lhokseumawe.

**[Live Demo](https://smart-lab-tik-6f2a7.web.app/)**

---

## About

Smart Lab TIK is a web application developed to help students and lecturers access laboratory information, check availability, view usage schedules, and submit laboratory reservation requests.

The application uses Firebase services for authentication and data management.

## Key Features

- User authentication for students, lecturers, and administrators.
- Laboratory information and availability.
- Laboratory usage schedules.
- Online laboratory reservations.
- Reservation history and status monitoring.
- Admin approval and rejection of reservations.
- Reservation time and schedule validation.

## Application Screenshots

**1. Login Page**

![Login Page](screenshots/login.png)

**2. Dashboard**

![Dashboard](screenshots/dashboard.png)

**3. Laboratory List**

![Laboratory List](screenshots/laboratories.png)

**4. Laboratory Detail**

![Laboratory Detail](screenshots/laboratory-detail.png)

**5. Reservation Form**

![Reservation Form](screenshots/reservation-form.png)

**6. My Reservations**

![My Reservations](screenshots/my-reservations.png)

**7. Admin Reservation Approval**

![Admin Approval](screenshots/admin-approval.png)

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Web application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Database |
| Firebase Hosting | Web deployment |
| Git & GitHub | Version control |

## User Roles

| Role | Access |
|---|---|
| Mahasiswa | View laboratories and submit reservations |
| Dosen | View laboratory and reservation information |
| Admin | Manage and review reservations |

## Installation

Clone the repository:

```bash
git clone https://github.com/Haikal412006/smart-lab-tik.git
```

Open the application directory:

```bash
cd smart-lab-tik/app
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run -d chrome
```

## Deployment

```bash
flutter build web
firebase deploy --only hosting
```

## Live Demo

https://smart-lab-tik-6f2a7.web.app/

---

## Developer

**Haikal**

Computer Network Engineering Student  
Politeknik Negeri Lhokseumawe

[GitHub Profile](https://github.com/Haikal412006)

