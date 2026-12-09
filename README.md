# Real-Time Driving Theory Mock Exam System

## Project Overview

The Real-Time Driving Theory Mock Exam System is a Flutter-based application designed to manage driving theory mock examinations for different driving license categories.

The system consists of two main applications:

- **Examiner App:** Allows examiners to manage driving categories, create and manage exams, organize questions, monitor candidate sessions, and view examination results.
- **Candidate App:** Allows candidates to access assigned exams, answer True/False questions, and submit their answers.

The system aims to provide an organized examination process with real-time monitoring and centralized data management using Firebase.

---

# Team Members & Responsibilities

| Team Member | Responsibilities |
|---|---|
| **Sama** | Examiner App Development, Firebase Integration, Firestore Data Management, and Real-Time Monitoring Integration. |
| **Salma** | Candidate App Development, Backend Development, Firebase Configuration, and Candidate Data Integration. |

---

# 1. Examiner App – Developed by Sama

## Overview

The Examiner App is developed using Flutter and Dart. It provides an interface for examiners to manage driving theory mock exams and organize the examination process.

## Features

### 1.1 Dashboard
- Displays an overview of the examination system.
- Provides access to the main application sections.
- Displays examination-related information.

### 1.2 Categories Management
- View available driving license categories.
- Add new categories.
- Edit existing categories.
- Delete categories.
- Attach images to categories.

Examples of driving categories:
- Private Motorbike
- Commercial Truck
- Passenger Car

### 1.3 Exams Management
- View available exams.
- Create new exams.
- Assign exams to driving categories.
- Set exam titles and dates.
- Specify exam duration.
- Choose whether candidates can see their final scores.
- Edit and delete exams.

### 1.4 Questions Management
- Add True/False questions to exams.
- Specify the correct answer for each question.
- Edit existing questions.
- Delete questions.

### 1.5 Exam Details
- Display exam information.
- View questions associated with an exam.
- Manage the exam question list.

### 1.6 Monitoring
- Display the monitoring overview.
- Display candidate session information when available.
- Track candidate status and answered questions.
- Monitor examination progress.
- Support real-time monitoring through Firebase integration.

### 1.7 Results Management
- Display candidate examination results.
- Show scores and correct answers.
- Support result retrieval from Firestore.

---

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | User interface development |
| Dart | Programming language |
| Provider | State management |
| Material Design | UI components and styling |
| Image Picker | Selecting category images |
| Firebase Core | Firebase initialization |
| Cloud Firestore | Cloud database and real-time data synchronization |
| Firebase Storage | Image storage, if required |

---

## Project Architecture

The Examiner App follows a feature-based folder structure to organize the application into reusable and maintainable modules.

```text
lib/
│
├── core/
│   ├── constants/
│   ├── theme/
│   │   └── app_theme.dart
│   └── widgets/
│       ├── app_header.dart
│       ├── picked_image.dart
│       └── section_title.dart
│
├── features/
│   │
│   ├── categories/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/
│   │       └── widgets/
│   │
│   ├── exams/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/
│   │       └── widgets/
│   │
│   ├── home/
│   │   └── presentation/
│   │       └── screens/
│   │
│   ├── monitoring/
│   │   ├── data/
│   │   │   └── models/
│   │   └── presentation/
│   │       ├── providers/
│   │       └── screens/
│   │
│   └── results/
│       └── presentation/
│           └── screens/
│
└── main.dart
```

---

## State Management

The Provider package is used to manage application state.

### CategoriesProvider
Responsible for:
- Retrieving categories.
- Adding categories.
- Updating categories.
- Removing categories.

### ExamsProvider
Responsible for:
- Managing exams.
- Creating and updating exams.
- Removing exams.
- Adding, updating, and deleting questions.

### MonitoringProvider
Responsible for:
- Managing candidate sessions.
- Updating candidate session information.
- Tracking candidate progress and status.

---

## UI Design

The Examiner App uses a consistent Light Theme with Deep Navy Blue and Teal as its primary colors.

| Color | Hex Code | Usage |
|---|---|---|
| Primary – Deep Navy Blue | `#173B67` | AppBar, primary buttons, navigation |
| Secondary – Teal | `#18A999` | Highlights and secondary actions |
| Background | `#F5F7FB` | Main screen background |
| Surface | `#FFFFFF` | Cards and dialogs |
| Primary Text | `#172B4D` | Main text |
| Secondary Text | `#718096` | Supporting text |
| Success | `#21966B` | Success states |
| Warning | `#E5A33D` | Warning states |
| Error | `#D94B4B` | Error states |

---

## Running the Examiner App

### Prerequisites
- Flutter SDK
- Dart SDK
- Android Studio or Android Emulator

### Installation

Clone the repository and navigate to the Examiner App directory.

Install dependencies:

```bash
flutter pub get
```

### Run the Application

```bash
flutter run
```

---

## Firebase Integration – Sama

Sama is responsible for integrating Firebase into the Examiner App.

The integration tasks include:

- Connecting the Examiner App to the shared Firebase project.
- Initializing Firebase in Flutter.
- Connecting categories to Cloud Firestore.
- Connecting exams and questions to Cloud Firestore.
- Retrieving and updating examination data.
- Integrating real-time candidate session monitoring.
- Retrieving candidate results.
- Synchronizing data with the Candidate App.

**Integration Status:** In Progress.

---

# 2. Candidate App – Developed by Salma

## Overview

The Candidate App allows candidates to participate in driving theory mock exams and submit their answers.

## Features

This section will be completed by Salma and will include:

- Candidate registration and authentication.
- Viewing available or assigned exams.
- Accessing exam questions.
- Answering True/False questions.
- Submitting exam answers.
- Viewing examination results when permitted.
- Managing candidate examination sessions.

## Technologies Used

To be completed by Salma.

## Project Architecture

To be completed by Salma.

## Running the Candidate App

To be completed by Salma.

---

# 3. Backend & Firebase Configuration – Salma

Salma is responsible for the backend development and shared Firebase configuration.

This section will include:

- Firebase project configuration.
- Cloud Firestore database structure.
- Collections and document fields.
- Authentication configuration.
- Candidate data management.
- Exam participation and answer submission.
- Candidate session updates.
- Data synchronization between both applications.

**Backend Status:** In Progress.

---

# 4. Real-Time System Integration

The Examiner App and Candidate App will share the same Firebase project and Firestore database.

The integration is intended to support:

- Synchronizing categories and exams.
- Retrieving assigned exams.
- Submitting candidate answers.
- Updating candidate examination sessions.
- Monitoring candidate progress.
- Retrieving examination results.

Real-time updates will use Cloud Firestore listeners where appropriate.

---

# 5. Future Improvements

- Complete Firebase integration.
- Implement shared authentication and role management.
- Improve real-time monitoring.
- Add complete results management.
- Add robust error handling and loading states.
- Improve data validation and security rules.

---

# 6. Team Information

| Name | Project Role |
|---|---|
| **Sama** | Examiner App Developer & Firebase Integration |
| **Salma** | Candidate App Developer & Backend/Firebase Configuration |

---

## Project Information

- **Project Name:** Real-Time Driving Theory Mock Exam System
- **Platform:** Android
- **Frontend Framework:** Flutter
- **Programming Language:** Dart
- **Database:** Firebase Cloud Firestore
- **State Management:** Provider
- **Development Status:** In Progress
