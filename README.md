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
    git clone https://github.com/yourusername/dentalink.git
    cd dentalink
    ```

2.  **Install Dependencies**
    ```bash
    flutter pub get
    ```

3.  **Environment Setup**
    Create a `.env` file in the root directory and configure your API keys:
    ```env
    API_URL=your_api_url
    GOOGLE_API_KEY=your_gemini_api_key
    # Add other necessary keys
    ```

4.  **Run the App**
    ```bash
    flutter run
    ```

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

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
