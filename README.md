# Stark Group VMS — Flutter Web Frontend (Assignment 2 Extended)

A responsive, enterprise-grade Vehicle Management System frontend built with **Flutter Web**, strictly adhering to **Clean Architecture**, feature-driven folder organization, and modern enterprise SaaS UI/UX design patterns.

The frontend interfaces exclusively with the Assignment 2 Spring Boot REST API (`stark-vms-backend-extend`) providing real-time user authentication, JWT session security, fleet tracking, debounced search, server-side filtering/sorting/pagination, vehicle lifecycle management, vehicle document upload & expiry tracking, vehicle maintenance history, driver management, driver-vehicle assignment, and live dashboard summary statistics.

---

## 1. Project Overview

- **Application Title:** Stark Group VMS
- **Repository:** `stark_vms_frontend`
- **Application Target:** Flutter Web (Desktop, Tablet, and Mobile browsers)
- **Backend Architecture:** Java 21 / Spring Boot 4 REST API (`stark-vms-backend-extend`)
- **Database:** TiDB Cloud / MySQL managed exclusively by the Spring Boot backend
- **Authentication:** Stateless Bearer JWT tokens stored in Web-secure storage

### Core Features (Assignment 1 + Assignment 2)
- **Live Fleet Dashboard:** Real-time statistics from `GET /dashboard/summary` — Total Vehicles, Active, Inactive, Under Maintenance, Available, Expired Documents, Expiring Soon Documents, Valid Documents, Total Documents, Total Maintenance Records, Total Maintenance Cost, Average Cost, Maintenance Cost by Type, Total Drivers, Assigned Drivers.
- **Vehicle Fleet Management:** Server-side debounced search (vehicle number, brand, model, driver), server-side filters (status, type, fuel, brand, model, color, year range), sorting, 0-indexed pagination with configurable page size, CRUD, and status transitions (`AVAILABLE`, `ACTIVE`, `INACTIVE`, `MAINTENANCE`) via `PATCH /vehicles/{id}/status`.
- **Register Vehicle with Documents:** The Register Vehicle screen includes a **Vehicle Documents** section where you can attach one or more documents (Registration Certificate, Tax Token, Insurance, Fitness Certificate, Other) with issue/expiry dates before saving. Once the vehicle is created, staged documents are uploaded automatically (`POST /vehicles/{id}/documents`) with batch progress; partial failures are reported while the vehicle stays registered. Staged file bytes are auto-disposed when leaving the screen.
- **Vehicle Details Screen:** Read-only overview with status badge, status transition dialog, driver assignment summary, vehicle documents summary (details/download), and maintenance history summary, with Edit Vehicle shortcuts to the management page.
- **Edit Vehicle Screen:** Full vehicle form plus Driver Assignment (assign/change/remove), Vehicle Documents (upload/list/details/download/delete), and Maintenance History (add/edit/delete, pagination, filters). The page heading uses the vehicle number rather than the numeric ID.
- **Vehicle Documents & Expiry Tracking:** Multipart upload with progress, PDF/JPG/PNG validation and 10 MB size limit, document type selection, issue/expiry dates, backend-authoritative expiry status badges (`VALID`, `EXPIRING_SOON`, `EXPIRED`, `NO_EXPIRY_DATE`), secure download/open, delete with confirmation, and a global Document Expiry Tracking screen with summary cards and tabs.
- **Vehicle Maintenance:** Full CRUD forms with validation, date picker, numeric cost input, workshop/vendor and notes; paginated maintenance history with total/average cost summaries and type/date filters.
- **Driver Management:** Full CRUD (list with search/status filter/pagination, add, details with assigned vehicles, edit, delete with confirmation and conflict handling).
- **Driver–Vehicle Assignment:** Assign active non-expired drivers, change assigned driver, remove assignment, view assignment history; assignment changes refresh vehicle lists, driver details and dashboard statistics.
- **Demo Data Seeding:** When backend tables are empty, the app idempotently creates demo drivers from existing vehicle driver names, vehicle documents (valid/expiring soon/expired/no expiry), and maintenance records through the real backend APIs so all Assignment 2 screens display realistic data.
- **Enterprise Design System & Color Palette:**
  - Deep Blue: `#1F4E79` — Navigation, sidebar, headings, headers.
  - Corporate Blue: `#5B9BD5` — Primary actions, buttons, highlights.
  - Soft Gray: `#F5F7FA` — Page background.
  - White: `#FFFFFF` — Cards, forms, tables, surfaces.
  - Charcoal: `#1F2937` — Main text.
  - Green: `#2E7D32` — Active and success states.
  - Red: `#D32F2F` — Delete, destructive, and error actions.
- **Robust Error Handling:** Graceful offline, timeout, 400 validation, 401 unauthorized, 403 forbidden, 404 not found, and 409 conflict handling with human-readable messages.
- **shadcn_ui Toast Feedback & Confirmation Dialogs:** Rich toast notifications and modal delete confirmation dialogs.

---

## 2. Vehicle Model & Enums

### Vehicle Fields
- `vehicleNumber`: Unique vehicle registration string (e.g. `DHA-METRO-GA-11-1001`)
- `vehicleType`: Category of vehicle (enum)
- `brand`: Manufacturer brand (e.g. `Toyota`, `Mercedes-Benz`)
- `model`: Model designation (e.g. `Corolla Altis`, `Sprinter`)
- `manufacturingYear`: Optional year of manufacture (`1900` to current year)
- `color`: Optional exterior color description
- `fuelType`: Engine fuel type (enum)
- `seatingCapacity`: Optional passenger seating capacity (`> 0`)
- `driverName`: Optional assigned driver name
- `driverPhone`: Optional assigned driver contact number
- `status`: Operational status (enum, default: `Available`)

### Backend Enums
- **VehicleType:** `CAR`, `SUV`, `MICROBUS`, `VAN`, `TRUCK`, `PICKUP`, `BUS`, `MOTORCYCLE`
- **FuelType:** `OCTANE`, `PETROL`, `DIESEL`, `CNG`, `LPG`, `HYBRID`, `ELECTRIC`
- **VehicleStatus:** `AVAILABLE` (legacy), `ACTIVE`, `INACTIVE`, `MAINTENANCE` (backend stores `Maintence`)
- **DocumentType:** `REGISTRATION`, `TAX_TOKEN`, `INSURANCE`, `FITNESS_CERTIFICATE`, `OTHER`
- **DocumentExpiryStatus:** `VALID`, `EXPIRING_SOON`, `EXPIRED`, `NO_EXPIRY_DATE`
- **MaintenanceType:** `OIL_CHANGE`, `TIRE_ROTATION`, `BRAKE_SERVICE`, `ENGINE_REPAIR`, `TRANSMISSION`, `BATTERY`, `INSPECTION`, `BODY_REPAIR`, `AC_SERVICE`, `OTHER`
- **DriverStatus:** `ACTIVE`, `INACTIVE`, `SUSPENDED`

---

## 3. Technology Stack

| Layer / Concern | Technology | Package Version |
|---|---|---|
| **Framework** | Flutter Web (Dart SDK 3.13+) | `Flutter 3.47.9` |
| **Architecture** | Clean Architecture (Domain, Data, Presentation, Core) | Feature-Based |
| **State Management** | Riverpod | `flutter_riverpod: ^3.5.0` |
| **HTTP Client** | Dio & Retrofit | `dio: ^5.11.1`, `retrofit: ^4.10.0` |
| **Serialization** | JSON Annotation & Builder | `json_annotation: ^4.12.0`, `json_serializable: ^6.15.2` |
| **Code Generation** | Build Runner & Retrofit Generator | `build_runner: ^2.17.1`, `retrofit_generator: ^10.3.3` |
| **Routing** | GoRouter (ShellRoute + Auth Redirects) | `go_router: ^18.1.4` |
| **Secure Token Storage** | Flutter Secure Storage (Web Cryptography / IndexedDB) | `flutter_secure_storage: ^11.2.0` |
| **Local Preferences** | Hive | `hive: ^2.2.3`, `hive_flutter: ^1.1.0` |
| **Design System** | shadcn_ui + Material 3 Design Tokens | `shadcn_ui: ^0.61.2` |
| **Loading Skeletons** | Skeletonizer | `skeletonizer: ^3.0.0` |
| **Pagination** | Infinite Scroll Pagination | `infinite_scroll_pagination: ^6.0.0` |
| **Date Formatting** | Intl | `intl: ^0.20.3` |

---

## 4. Architecture Explanation

The application follows strict **Clean Architecture** principles separated into four cohesive layers:

```text
               ┌─────────────────────────────────────┐
               │         Presentation Layer          │
               │  Screens, Widgets, Riverpod State   │
               └──────────────────┬──────────────────┘
                                  │ depends on
                                  ▼
               ┌─────────────────────────────────────┐
               │            Domain Layer             │
               │ Entities, Use Cases, Repositories   │
               │      (Pure Dart, zero HTTP)         │
               └──────────────────▲──────────────────┘
                                  │ implemented by
                                  │
               ┌──────────────────┴──────────────────┐
               │             Data Layer              │
               │   DTOs, Models, Retrofit Services,  │
               │        Repository Implementations   │
               └──────────────────┬──────────────────┘
                                  │ configured by
                                  ▼
               ┌─────────────────────────────────────┐
               │             Core Layer              │
               │   Config, Storage, Network, Theme   │
               └─────────────────────────────────────┘
```

1. **Domain Layer:** Pure Dart business logic independent of UI widgets and HTTP implementations. Contains entities (`UserEntity`, `VehicleEntity`, `VehiclePageEntity`, `DashboardSummaryEntity`, `VehicleDocumentEntity`, `MaintenanceRecordEntity`, `DriverEntity`, `DriverAssignmentEntity`), enums (`VehicleType`, `FuelType`, `VehicleStatus`, `DocumentType`, `DocumentExpiryStatus`, `MaintenanceType`, `DriverStatus`), file validation utilities (`document_file_utils.dart`), use cases (`GetDashboardSummaryUseCase`, `GetVehiclesUseCase`, `CreateVehicleUseCase`, `UpdateVehicleStatusUseCase`, etc.), and repository interfaces.
2. **Data Layer:** Handles API interaction, JSON serialization, and persistence. Contains Retrofit clients (`AuthApiService`, `VehicleApiService`, `DashboardApiService`, `DocumentApiService`, `MaintenanceApiService`, `DriverApiService`), Request/Response DTO models, data sources (including multipart upload and binary download), and repository implementations mapping DTOs to entities.
3. **Presentation Layer:** Riverpod 3 notifiers and `FutureProvider`s (`AuthNotifier`, `VehicleListNotifier`, `VehicleFormNotifier`, `VehicleDocumentsNotifier`, `RegistrationDocumentsNotifier`, `MaintenanceHistoryNotifier`, `DriverListNotifier`, `DriverFormNotifier`, `VehicleAssignmentNotifier`, `DocumentExpiryListNotifier`), responsive UI screens (`DashboardScreen`, `VehicleListScreen`, `VehicleAddScreen`, `VehicleEditScreen`, `VehicleDetailScreen`, `DocumentExpiryScreen`, `DriverListScreen`, `DriverAddScreen`, `DriverEditScreen`, `DriverDetailScreen`, `LoginScreen`, `RegisterScreen`), and reusable widgets.
4. **Core Layer:** Cross-cutting infrastructure: Dio client setup with authorization & logging interceptors, environment config (`API_BASE_URL`), Web-secure token storage, Hive initialization, centralized theme tokens matching the corporate palette, route definitions, validators, formatters, and web file picker/download helpers (with conditional exports for non-web test runs).

### Riverpod State Management & Lifecycle Conventions

- **`autoDispose` for route/screen-scoped state:** Vehicle documents, maintenance history, driver assignment, document expiry list, and registration documents use `autoDispose` (or `autoDispose.family`) so state and staged file bytes are released when screens leave the widget tree.
- **Scoped `select` reads:** Screens watch only the slice of state they render (e.g., `vehicleFormNotifierProvider.select(...)`, `registrationDocumentsProvider.select((s) => s.isUploading)`, upload dialog selects only `{isUploading, uploadProgress}`), preventing unrelated state changes (such as dashboard invalidation) from rebuilding entire screens.
- **Async mutation safety:** Notifiers guard state updates after `await` with `ref.mounted` so an auto-disposed provider never throws when a request completes after navigation.
- **No duplicate initial loads:** List notifiers start their initial load only when not already requested (`_requestSeq == 0`), and outdated responses are discarded via request sequence counters.
- **Debounce timers cleaned up:** Search/filter debounce `Timer`s are cancelled in `ref.onDispose`.
- **Cross-provider refresh:** Mutations invalidate only the affected providers (`dashboardSummaryProvider`, `vehicleListProvider`, `vehicleDetailProvider(id)`, `driverListProvider`, `driverDetailProvider(id)`, `driverVehiclesProvider(id)`, `vehicleAssignmentProvider(id)`).
- **Registration documents staging:** `registrationDocumentsProvider` stages picked files in memory, validates them client-side, uploads sequentially after vehicle creation with batch progress, and clears staged bytes once finished.

---

## 5. Installation Instructions

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Version `3.24.0` or newer)
- Google Chrome browser (for local web debugging)
- Running instance of the Assignment 2 Spring Boot backend (`stark-vms-backend-extend`) on `http://localhost:8080` (or configured remote URL via `--dart-define=API_BASE_URL=...`)

### Clone & Install
```bash
# Clone the repository
git clone https://github.com/your-org/stark_vms_frontend.git
cd stark_vms_frontend

# Download all project dependencies
flutter pub get
```

---

## 6. Code Generation

The project utilizes `build_runner` for generating Retrofit HTTP clients (`.g.dart`) and JSON serializers (`json_serializable`). Whenever models or service contracts are modified, run:

```bash
# Run code generation
dart run build_runner build --delete-conflicting-outputs
```

---

## 7. Environment & API Configuration

The frontend communicates exclusively with the Assignment 2 Spring Boot backend.
Production API base URL (default):

```text
https://stark-group-vms-backend-with-advanced.onrender.com/api/v1
```

`EnvConfig.apiBaseUrl` defaults to this Render URL. Override it at build or run time with Flutter's `--dart-define` flag.

### Local Development (local backend on port 8080)
```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080/api/v1
```

### Local Development against Render backend
```bash
flutter run -d chrome
```

### Production Build (Render backend — default)
```bash
flutter build web --release
```

### Production Build with explicit API URL
```bash
flutter build web --release --dart-define=API_BASE_URL=https://stark-group-vms-backend-with-advanced.onrender.com/api/v1
```

> **Render cold starts:** The free-tier Render service may take 50–60+ seconds to wake on the first request. The Dio client timeouts are set to 90 seconds to accommodate this.

---

## 8. Netlify Deployment Guide

The repository is pre-configured for Netlify via `netlify.toml`, `scripts/netlify_build.sh`, and `web/_redirects`:
- **Build command:** `bash scripts/netlify_build.sh` (installs Flutter `FLUTTER_VERSION` if the build image lacks it, runs `flutter pub get`, and builds with `--dart-define=API_BASE_URL=$API_BASE_URL`)
- **Publish directory:** `build/web`
- **Environment variables (already set in `netlify.toml`):**
  - `FLUTTER_VERSION=3.47.9`
  - `API_BASE_URL=https://stark-group-vms-backend-with-advanced.onrender.com/api/v1`
- **SPA routing:** `/* -> /index.html 200` for GoRouter deep links and refreshes.
- **Caching:** no-cache headers for `index.html`, `flutter_bootstrap.js`, `main.dart.js`, and `flutter_service_worker.js`; immutable caching for CanvasKit and Flutter assets.

### Option A — Connect Git Repository in Netlify UI (Recommended)
1. Push the repository to GitHub (`Stark-Group-VMS-frontend-with-Advanced-Fleet-Management-Features`).
2. In Netlify: **Add new site → Import an existing project → GitHub** and select the repository.
3. Netlify reads `netlify.toml` automatically. Confirm:
   - **Build command:** `bash scripts/netlify_build.sh`
   - **Publish directory:** `build/web`
   - **Environment variables:** `FLUTTER_VERSION=3.47.9`, `API_BASE_URL=https://stark-group-vms-backend-with-advanced.onrender.com/api/v1`
4. Click **Deploy site**. The site will be served at `https://<your-site>.netlify.app`.

### Option B — Build Locally and Drag & Drop / Netlify CLI
```bash
# 1. Build production bundle targeting the Render backend
flutter build web --release --dart-define=API_BASE_URL=https://stark-group-vms-backend-with-advanced.onrender.com/api/v1

# 2. Optional: deploy with Netlify CLI (requires `npx netlify login`)
npx netlify-cli deploy --prod --dir=build/web
```
Or drag and drop the `build/web` folder directly into Netlify's **Manual deploy** dropzone.

### Backend CORS on Render
- The deployed Render backend has CORS enabled for all origins (`CORS_ALLOWED_ORIGINS=*`) and reflects the request `Origin` with `Access-Control-Allow-Credentials: true`.
- If you restrict CORS later, add the Netlify origin in Render → Environment: `CORS_ALLOWED_ORIGINS=https://<your-site>.netlify.app`.

---

## 9. Verification & Testing

Run the complete verification pipeline after any task:

```bash
# 1. Clean build artifacts
flutter clean

# 2. Restore dependencies
flutter pub get

# 3. Regenerate Retrofit clients and JSON serializers
dart run build_runner build --delete-conflicting-outputs

# 4. Verify static analysis (zero errors/warnings)
flutter analyze

# 5. Run unit and widget tests
flutter test

# 6. Build production web bundle (Render backend is the default URL)
flutter build web --release
```

### Test Coverage
- `test/widget_test.dart` — validators, enums (including allowed status transitions with `AVAILABLE`), formatters, server-side vehicle filtering, pagination state, debounced search, pagination bar widget, page-size selector.
- `test/assignment2_features_test.dart` — Assignment 2 DTO parsing, document file validation, Dio error mapping, maintenance CRUD/history notifier, driver CRUD/search, assignment lifecycle.
- `test/registration_documents_test.dart` — staged registration documents, date validation, batch upload with partial failures.
