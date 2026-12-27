# AssetTrack Pro

**Smart Enterprise IT Asset Lifecycle and Audit Management System**

[![Flutter](https://shields.io)](https://flutter.dev)
[![Dart](https://shields.io)](https://dart.dev)
[![Firebase](https://shields.io)](https://google.com)

---

## Project Overview

**AssetTrack Pro** is a cross-platform enterprise IT asset management application built with **Flutter** and **Google Firebase**. Modeled around a fictional enterprise case study—**Oman Infrastructure Technology Services (OITS)**—the application streamlines hardware asset registration, department-level allocation, maintenance cost calculation, and periodic physical audit verification in a centralized cloud database.

> **Case Study Note:** *Oman Infrastructure Technology Services (OITS)* is a fictional organization created solely for academic demonstration and software engineering evaluation. All employee accounts, asset tags, and cost records are simulated test data.

---

## Business Problem

Enterprise IT departments frequently rely on disconnected spreadsheets or manual paper logs to track hardware inventory, maintenance expenses, and periodic audits. This creates four operational risks:

1. **Fragmented Inventory Visibility:** Difficulty determining real-time asset availability, department ownership, and total hardware valuation.
2. **Uncontrolled Edits:** Direct spreadsheet editing leads to accidental overwrites of critical asset tags and purchase records.
3. **Unlogged Maintenance Costs:** Ad-hoc labor and spare-part calculations are rarely tied back to persistent financial history.
4. **Inconsistent Audit Trails:** Physical verification dates, hardware conditions, and auditor remarks lack standardized cloud records.

**AssetTrack Pro** addresses these challenges through authenticated cloud access, read-only-first record inspection, persistent Firestore transactions, and structured audit logging.

---

## Features

### 1. Employee Authentication & Registration
* Email/password registration and login powered by **Firebase Authentication**.
* Employee profile creation in Cloud Firestore (`users/{userId}`) storing full name, department, and work email.
* Session persistence via `FirebaseAuth.instance.authStateChanges()` and secure sign-out.

### 2. Enterprise Asset Management (CRUD)
* **Insert:** Register new IT assets with unique asset tags, asset names, assigned departments, purchase costs (in OMR), and statuses (`Available`, `Assigned`, `Maintenance`, `Retired`).
* **Report View & Search:** Real-time dashboard displaying live KPI summary cards (Total Assets, Available, In Maintenance, and Total Value in OMR) with instant search (by tag, name, or department) and status filtering.
* **Update (Read-Only First):** Opening an existing asset displays its fields in read-only mode first; clicking **Enable Editing** unlocks fields to prevent accidental modifications.
* **Delete:** Confirmation prompt prior to permanent deletion from Cloud Firestore.

### 3. Maintenance Cost Management
* Calculates service expenses using the standard maintenance formula:
  `Total Maintenance Cost (OMR) = (Hours Worked × Hourly Rate) + Parts Cost`
* Saves maintenance transactions to Cloud Firestore (`maintenance` collection) and displays persistent maintenance history.

### 4. Periodic Audit Verification
* Dedicated physical audit workflow (`lib/audit_screen.dart`) allowing staff to select registered assets, pick an audit date, record physical condition (`Good`, `Fair`, `Needs Maintenance`, `Damaged`), assign verification status (`Verified`, `Discrepancy Found`, `Missing`, `Pending Follow-up`), and record auditor remarks.
* Displays a live **Audit History** feed persisted in Cloud Firestore (`audits` collection).

---

## Technology Stack

| Component | Technology |
| :--- | :--- |
| **Frontend Framework** | Flutter (Dart) |
| **UI Design System** | Material 3 (`material_ui`) |
| **Authentication** | Firebase Authentication (Email/Password) |
| **Cloud Database** | Cloud Firestore (NoSQL real-time database) |
| **Tested Platforms** | Web (Google Chrome) & Android target configuration |
| **Version Control** | Git & GitHub |

---

## Firebase Configuration & Security

AssetTrack Pro connects to Firebase (`assettrack-pro-e38d3`) via `lib/firebase_options.dart` generated with FlutterFire CLI for **Web** and **Android**.

### Firestore Collections & Security Model
Data access is enforced at the database layer using **Cloud Firestore Security Rules** with a **user-owned isolation model (`ownerId`)**:

* `users/{userId}`: Accessible only to the authenticated employee whose `uid` matches `userId`.
* `assets/{assetId}`: Stores `ownerId == request.auth.uid`; authenticated users can create, read, update, and delete only their own asset documents, and updates must preserve ownership.
* `maintenance/{maintenanceId}` & `audits/{auditId}`: Scoped by `ownerId` so maintenance transactions and audit logs remain tied to authenticated employees.

---

## Setup Instructions

### Prerequisites
* [Flutter SDK](https://flutter.dev) (`3.50.4` or compatible)
* [Firebase CLI](https://google.com) & [FlutterFire CLI](https://flutter.dev)
* Google Chrome (for local web testing)

### Local Installation & Run

1. **Clone the repository:**
   ```bash
   git clone https://github.com<your-username>/assettrack-pro-flutter.git
   cd assettrack-pro-flutter
