# AssetTrack Pro

### Smart Enterprise IT Asset Lifecycle and Audit Management System

**AssetTrack Pro** is a Flutter and Firebase application designed to support enterprise IT asset registration, maintenance cost tracking, periodic audit verification and cloud-based reporting.

Developed as an individual academic project for the **Mobile Application Development (COMP 30040.2)** module at Middle East College, Oman.

**Developer:** Kevin Mathew Jacob  
**Academic Session:** Fall 2026  
**Technologies:** Flutter, Dart, Firebase Authentication, Cloud Firestore, Git and GitHub

---

## 1. Project Overview

AssetTrack Pro provides a centralized application for managing IT equipment throughout its operational lifecycle.

The application enables authenticated users to:

- Register and manage IT assets.
- Track asset departments and operational status.
- Calculate and record maintenance expenses.
- Conduct periodic physical asset verification.
- View stored asset, maintenance and audit records.
- Access records through a cloud-connected application.

### Case Study Organization

**Oman Infrastructure Technology Services (OITS)**

OITS is a fictional enterprise created exclusively for academic demonstration.

The case study represents an organization managing IT assets across departments such as:

- Information Technology
- Engineering
- Finance
- Human Resources
- Operations

**Disclaimer:** AssetTrack Pro is an independent academic project. It is not developed for, affiliated with or deployed at any real organization. All demonstration records are fictional.

---

## 2. Business Problem

Enterprise IT departments require accurate information about equipment ownership, condition, maintenance history and periodic audit results.

Manual tracking methods can create several challenges.

### Fragmented Asset Information

Asset details maintained across spreadsheets or separate departmental records can make inventory verification difficult.

### Inconsistent Asset Updates

Manual record modifications may introduce incorrect information or accidental changes.

### Unrecorded Maintenance Expenses

Repair costs may not be consistently associated with individual assets.

### Limited Audit Visibility

Periodic physical inspections require structured records of asset condition, verification status and remarks.

### Proposed Solution

AssetTrack Pro addresses these challenges through:

- Authenticated user access.
- Centralized cloud storage.
- Structured asset registration.
- Controlled asset editing and deletion.
- Maintenance cost calculations.
- Persistent maintenance records.
- Audit verification and history.
- Searchable asset reports.

---

## 3. Application Features

### 3.1 Employee Authentication and Registration

Implemented using Firebase Authentication.

Features include:

- Email/password registration.
- Employee login.
- User profile creation.
- Department information.
- Input validation.
- Authentication error messages.
- Session persistence.
- Logout.

Employee profile information is stored in:

`users/{userId}`

Firebase Authentication manages user credentials separately from Firestore profile records.

---

### 3.2 IT Asset Management

The application supports Create, Read, Update and Delete operations.

#### Register Asset

Users can register equipment using:

- Asset Tag
- Asset Name
- Department
- Purchase Cost (OMR)
- Asset Status

Supported asset statuses:

- Available
- Assigned
- Maintenance
- Retired

#### View Assets

Registered assets are displayed using Firestore-backed records.

The dashboard includes:

- Total registered assets.
- Asset inventory list.
- Search by asset tag or name.
- Asset status and purchase cost.

#### Update Asset

Users can select an existing asset and modify permitted fields.

The asset tag is disabled during editing to reduce accidental identifier changes.

#### Delete Asset

Users can delete an asset after confirming the operation.

Changes are stored in Cloud Firestore.

---

### 3.3 Maintenance Management

The Maintenance Management module records service activities associated with registered assets.

Users can:

1. Select an existing asset.
2. Enter a maintenance description.
3. Enter hours worked.
4. Enter hourly labor rate.
5. Enter parts cost.
6. Calculate the total maintenance cost.
7. Save the transaction.
8. View maintenance history.

#### Maintenance Cost Formula

Total Maintenance Cost = (Hours Worked × Hourly Rate) + Parts Cost

Example:

| Item | Value |
|---|---:|
| Hours Worked | 4 |
| Hourly Rate | 12 OMR |
| Parts Cost | 15 OMR |
| **Total Maintenance Cost** | **63 OMR** |

Maintenance records are stored in the Firestore `maintenance` collection.

---

### 3.4 Asset Audit Verification

The Audit Verification module supports periodic inspection of registered IT assets.

Users can:

- Select an existing asset.
- Choose an audit date.
- Record the physical condition.
- Select a verification status.
- Enter audit remarks.
- Save the audit result.
- View previous audit records.

Supported asset conditions:

- Good
- Needs Repair
- Damaged
- Missing

Supported verification statuses:

- Verified
- Pending
- Not Verified

Audit records are stored in the Firestore `audits` collection.

---

### 3.5 Asset Reports

The application provides:

- Asset inventory viewing.
- Total registered asset count.
- Asset search.
- Maintenance transaction history.
- Audit verification history.

Firestore snapshot streams allow the application to display updated records.

---

## 4. Technology Stack

| Component | Technology |
|---|---|
| Frontend Framework | Flutter |
| Programming Language | Dart |
| UI Design | Material 3 |
| Authentication | Firebase Authentication |
| Cloud Database | Cloud Firestore |
| Firebase Configuration | FlutterFire CLI |
| Development Environment | Visual Studio Code |
| Version Control | Git |
| Repository Hosting | GitHub |
| Verified Development Platform | Google Chrome |
| Configured Mobile Target | Android |

---

## 5. Firebase Architecture

AssetTrack Pro uses Firebase services for authentication and persistent data storage.

### Firebase Authentication

Provides:

- Account registration.
- Email/password login.
- Authentication state monitoring.
- Logout.

### Cloud Firestore

Stores:

- User profiles.
- IT asset records.
- Maintenance transactions.
- Audit verification records.

### Firebase Project

Project ID:

`assettrack-pro-e38d3`

Firebase configuration is generated through FlutterFire CLI.

The generated configuration file is:

`lib/firebase_options.dart`

---

## 6. Firestore Database Structure

### Collection: users

Fields:

- name
- email
- department
- role
- createdAt

### Collection: assets

Fields:

- ownerId
- assetTag
- name
- department
- purchaseCost
- status
- createdAt

### Collection: maintenance

Fields:

- ownerId
- assetId
- assetTag
- description
- hoursWorked
- hourlyRate
- partsCost
- totalCost
- serviceDate

### Collection: audits

Fields:

- ownerId
- assetId
- assetTag
- condition
- verificationStatus
- remarks
- auditDate
- createdAt

---

## 7. Database Security

Cloud Firestore Security Rules restrict record access based on authenticated user identity.

The application uses a user-owned data model.

- Users access their own profile documents.
- Asset records are associated with an authenticated owner.
- Maintenance records contain an owner identifier.
- Audit records contain an owner identifier.
- Asset ownership must remain unchanged during updates.

The current implementation is an academic prototype and does not yet provide organization-wide role-based administration.

---

## 8. Project Structure

```text
assettrack_pro/
|
|-- lib/
|   |-- main.dart
|   |-- firebase_options.dart
|   |-- maintenance_screen.dart
|   |-- audit_screen.dart
|   |-- firebase_connection_test.dart
|
|-- android/
|-- ios/
|-- web/
|-- macos/
|-- linux/
|-- windows/
|-- test/
|
|-- pubspec.yaml
|-- pubspec.lock
|-- firebase.json
|-- README.md
```

### Main Files

**main.dart**

Application initialization, Firebase Authentication, registration, dashboard and asset CRUD.

**maintenance_screen.dart**

Maintenance transactions, cost calculation and maintenance history.

**audit_screen.dart**

Audit verification, condition tracking and audit history.

**firebase_options.dart**

FlutterFire-generated Firebase configuration.

---

## 9. Installation and Setup

### Prerequisites

Install:

- Flutter SDK
- Dart SDK
- Visual Studio Code or another Flutter-compatible IDE
- Firebase CLI
- FlutterFire CLI
- Google Chrome for web testing

### Step 1: Clone the Repository

```bash
git clone https://github.com/Kevin-Mathew-Jacob/assettrack-pro-flutter.git
```

### Step 2: Open the Project

```bash
cd assettrack-pro-flutter
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Configure Firebase

Create or select a Firebase project.

Enable:

- Firebase Authentication with Email/Password.
- Cloud Firestore.

Configure appropriate Firestore Security Rules.

Run:

```bash
flutterfire configure --platforms=web,android
```

Ensure the generated Firebase configuration corresponds to the Firebase project being used.

### Step 5: Run the Application

```bash
flutter run -d chrome
```

### Step 6: Analyze the Code

```bash
flutter analyze
```

---

## 10. Testing

The application has been developed and tested using Flutter on Google Chrome.

Development testing has included:

- User registration.
- Firebase login.
- Asset registration.
- Asset viewing.
- Maintenance cost calculation.
- Maintenance transaction storage.
- Audit verification storage.
- Firestore connectivity.

Additional regression testing and Android deployment verification are recommended before production use.

---

## 11. Future Enhancements

Potential improvements include:

- QR code scanning for asset identification.
- Organization-wide role-based access control.
- Department-specific dashboards.
- Exportable PDF and CSV reports.
- Automated audit reminders.
- Offline data synchronization.
- Advanced asset lifecycle analytics.
- Maintenance scheduling.
- Asset depreciation calculations.

These are proposed enhancements and are not claimed as implemented features.

---

## 12. Academic Information

**Project:** AssetTrack Pro  
**Module:** COMP 30040.2 – Mobile Application Development  
**Institution:** Middle East College, Oman  
**Academic Session:** Fall 2026  
**Developer:** Kevin Mathew Jacob  
**Project Type:** Individual Mini Project

---

## 13. Repository

**GitHub Repository:**

https://github.com/Kevin-Mathew-Jacob/assettrack-pro-flutter

---

## 14. Disclaimer

This repository contains an academic software prototype developed for educational and portfolio purposes.

Oman Infrastructure Technology Services (OITS) is fictional.

The application is not intended for production deployment without additional security testing, access-control improvements and platform validation.

---

**Developed by Kevin Mathew Jacob**
