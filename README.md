# Dentalink 🦷

**Dentalink** is a comprehensive mobile application designed to bridge the gap between dental patients and dentists. Built with Flutter, it offers a seamless platform for dental health management, appointment booking, remote consultations, and AI-powered self-diagnosis.

## 📱 Overview

Dentalink serves two primary user roles: **Patients** and **Doctors**. It simplifies the dental care process by digitizing appointment scheduling, medical records, and prescriptions, while also providing educational resources to promote oral hygiene.

## ✨ Key Features

### For Patients 👤
*   **Easy Booking**: Schedule appointments with dentists based on availability and location.
*   **Online Consultation**: Chat and video consultation capabilities with dental professionals.
*   **AI Diagnosis**: Utilize AI analysis (powered by Gemini) for preliminary dental health checks.
*   **Health Records**: Digital access to consultation history and prescriptions (*Resep*).
*   **Education Hub**: Access to curated articles and videos on dental health.
*   **Gamification**: Earn **DentaPoints** for active engagement and redeem vouchers.
*   **Loyalty System**: Tier-based membership (Silver, Gold, Platinum).

### For Doctors 👨‍⚕️
*   **Practice Management**: comprehensive dashboard to view upcoming schedules and patient queues.
*   **Digital Prescriptions**: Create and manage patient prescriptions digitally.
*   **Patient History**: Access detailed medical history and past consultation records.
*   **Statistics**: View practice performance and consultation insights.
*   **Chat Management**: Direct communication channel with patients.

## 🛠️ Tech Stack

*   **Framework**: [Flutter](https://flutter.dev/) (Dart)
*   **State Management**: Provider
*   **Navigation**: Custom Routing & AppLinks (Deep Linking)
*   **Backend & Networking**:
    *   `http` & `socket_io_client` for API and real-time features.
    *   Firebase / Local Notifications.
*   **AI Integration**: `google_generative_ai` (Gemini API).
*   **Maps**: `flutter_map` with `latlong2`.
*   **UI Components**: `table_calendar`, `flutter_quill`, `google_fonts` (Instrument Sans, Poppins).

## 🚀 Getting Started

### Prerequisites

*   **Flutter SDK**: >=3.9.2
*   **Dart SDK**: Compatible with Flutter version
*   **Android Studio** / **VS Code** with Flutter extensions

### Installation

1.  **Clone the repository**
    ```bash
    git clone https://github.com/halimaelfath/dentalink.git
    cd dentalink
    ```

2.  **Install Dependencies**
    ```bash
    flutter pub get
    ```

3.  **Environment Setup**
    Copy the example file and update it for the device and backend you are using:
    ```powershell
    Copy-Item .env.example .env
    ```

    On macOS or Linux:
    ```bash
    cp .env.example .env
    ```

    Configure these values in `.env`:
    ```env
    BASE_URL=https://your-api.example.com/api
    WEBSOCKET_URL=wss://your-api.example.com
    GEMINI_API_KEY=your_gemini_api_key
    ```

    The example file uses localhost for local development. A deployed app needs a
    publicly reachable API using HTTPS and a WebSocket endpoint using WSS. `.env`
    is ignored by Git; do not commit it. Values bundled in a Flutter app, including
    the Gemini key, can be extracted, so a production app should call Gemini through
    a protected backend rather than embedding a private key in the client.
    For the Android emulator, use `http://10.0.2.2:8000/api` to reach a backend
    running on the development computer. A physical phone needs the computer's
    reachable LAN address instead.

4.  **Run the App**
    ```bash
    flutter run
    ```

### Release builds

Run the checks before creating release builds:

```bash
flutter analyze
flutter test
```

Build an Android APK for portfolio distribution:

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. The current
Android application ID is `com.example.dentalink`, and the release build uses the
debug signing key. Choose a unique application ID and configure a private upload key
before publishing to Google Play.

Build the web app:

```bash
flutter build web --release
```

Upload the contents of `build/web` to a static web host. If hosting under a
subdirectory, set the matching base path, for example:

```bash
flutter build web --release --base-href /dentalink/
```

For a Vercel deployment, install and log in to the Vercel CLI, then deploy the
generated static bundle:

```bash
flutter build web --release
vercel deploy build/web --prod
```

The Vercel rewrite configuration is included in the web bundle for Flutter's
client-side routes. Configure the production API and WebSocket URLs in `.env`
before building; localhost endpoints only work on the development machine. Values
bundled into Web and Android builds can be extracted, so never put server
credentials or private keys in `.env`.

## 📂 Project Structure

```
dentalink/
├── lib/
│   ├── core/            # Core utilities, services, and providers
│   ├── features/        # Feature-based architecture
│   │   ├── doctor/      # Doctor-specific screens and logic
│   │   └── patient/     # Patient-specific screens and logic
│   ├── models/          # Data models
│   ├── screens/         # Shared/Auth screens (Login, Register, Splash)
│   └── main.dart        # Entry point and routing configuration
└── pubspec.yaml         # Dependencies and assets
```
