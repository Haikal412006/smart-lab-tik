# Smart Lab TIK

\<p align="center">   \<strong>Laboratory Information & Reservation System\</strong>   \<br>   A web-based application for laboratory information and reservation management at Politeknik Negeri Lhokseumawe.   \<br>\<br>   \<a href="[https://smart-lab-tik-6f2a7.web.app/](https://smart-lab-tik-6f2a7.web.app/)">Live Demo\</a> \</p>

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

\<table>   \<tr>     \<td width="50%">       \<strong>Login Page\</strong>\<br>       \<img src="screenshots/login.png" width="100%">     \</td>     \<td width="50%">       \<strong>Dashboard\</strong>\<br>       \<img src="screenshots/dashboard.png" width="100%">     \</td>   \</tr>   \<tr>     \<td>       \<strong>Laboratory List\</strong>\<br>       \<img src="screenshots/laboratories.png" width="100%">     \</td>     \<td>       \<strong>Laboratory Detail\</strong>\<br>       \<img src="screenshots/laboratory-detail.png" width="100%">     \</td>   \</tr>   \<tr>     \<td>       \<strong>Reservation Form\</strong>\<br>       \<img src="screenshots/reservation-form.png" width="100%">     \</td>     \<td>       \<strong>My Reservations\</strong>\<br>       \<img src="screenshots/my-reservations.png" width="100%">     \</td>   \</tr>   \<tr>     \<td colspan="2" align="center">       \<strong>Admin Reservation Approval\</strong>\<br>       \<img src="screenshots/admin-approval.png" width="85%">     \</td>   \</tr> \</table>

## Technology Stack

| Technology              | Purpose                     |
| ----------------------- | --------------------------- |
| Flutter                 | Web application development |
| Dart                    | Programming language        |
| Firebase Authentication | User authentication         |
| Cloud Firestore         | Database                    |
| Firebase Hosting        | Web deployment              |
| Git & GitHub            | Version control             |

## User Roles

| Role      | Access                                      |
| --------- | ------------------------------------------- |
| Mahasiswa | View laboratories and submit reservations   |
| Dosen     | View laboratory and reservation information |
| Admin     | Manage and review reservations              |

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

Configure Firebase for your own project, then run:

```bash
flutter run -d chrome
```

## Deployment

Build the web application:

```bash
flutter build web
```

Deploy using Firebase Hosting:

```bash
firebase deploy --only hosting
```

## Live Demo

**Application:** [https://smart-lab-tik-6f2a7.web.app/](https://smart-lab-tik-6f2a7.web.app/)

---

## Developer

**Haikal**
Computer Network Engineering Student
Politeknik Negeri Lhokseumawe

[GitHub Profile](https://github.com/Haikal412006)

\<p align="center">
&#x20; \<sub>Developed as an academic project.\</sub>
\</p>
