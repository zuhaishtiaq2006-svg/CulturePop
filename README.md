# CulturePop — Interactive World Tour 🌍

CulturePop is a cross-platform **Flutter** mobile application designed for exploring world cultures, cuisines, languages, festivals, traditions, attire, and travel essentials across **25 countries**. Built with **Firebase** (Authentication + Cloud Firestore) and structured using **MVVM architecture (`Provider`)**.

---

## ✨ Key Features

- **Onboarding & Authentication:** Animated 2-slide onboarding, Firebase Email/Password Login & Sign Up, Forgot Password reset flow, and automatic auth routing via `AuthGate`.
- **Dynamic Home Screen:** Personalized greeting, synced circular profile picture, daily rotating featured country, **Spin the Globe** mystery destination wheel, Culture Bite of the Day, and smart *Continue Exploring* cards.
- **Explore (25 Countries):** Live search (by country, city, motto, or dish), continent & favorites filter chips, direct Google Maps links (`url_launcher`), and cloud-synced bookmarks.
- **Country Culture Journal (9 Modules per Country):**
  - **Cities & Landmarks:** Popular places, local secrets, transit info, travel tips & Google Maps integration.
  - **Food & Step-by-Step Recipes:** Category filters, Firestore-synced favorite hearts, interactive checkable recipe steps (prep/cook time, servings, difficulty & chef tip), and a dedicated **Saved Dishes Cookbook**.
  - **Festivals & Events:** Major celebrations, timing, rituals & visitor tips.
  - **Wear the Culture (Attire):** Full-frame traditional outfit views with pinch-to-zoom popups.
  - **Phrases, Real Voice & Live Translator:** Real pronunciation via `flutter_tts` plus an **unrestricted Live Translator** (auto-detect, any language, multi-line/long text support, and voice playback).
  - **Traditions & Etiquette:** Cultural rituals, *Do's & Don'ts*, and interesting facts.
  - **Culture Quiz:** Multiple-choice quiz with explanations that unlocks official passport stamps in Firestore.
  - **3D Flip Postcard Studio:** 4 frame styles (*Polaroid, Airmail, Sunset Gold, Midnight*), 6 photo filters, city scenes, stamps, stickers, To/From fields, message templates, and 3D flip back view saved to Firestore.
  - **Budget & Currency Calculator:** Travel style selector (*Budget / Comfort / Luxury*), days & travelers controls, live **PKR / USD / Local** totals & converter, money tips, and emergency/safety essentials.
- **World Passport:** Leather-style passport cover with the user's real name & circular photo, **5 tappable Continent Progress Rings**, stamped countries grid, and achievement badges.
- **Travel Notes (Full Firestore CRUD):** Create, read, update, and delete destination bucket-list notes in real time.
- **Profile & Theme:** Light Mode default with manual Dark Mode toggle, gallery/emoji circular profile picture (compressed Base64 stored in Firestore), editable bio, floating personal stats, 2×2 travel toolkit, tappable badges, and Logout confirmation.

---

## 🏗️ Architecture (MVVM with Provider)

The project follows **Model–View–ViewModel (MVVM)** using `provider` (`ChangeNotifier`):

- **Models & Data (`lib/models/`, `lib/data/`):** `Country`, `City`, `FoodItem`, `Postcard`, `TripNote`, `ExplorerBadge`, serializers (`CountrySerializer` & `CultureIcons`), 25 country datasets, and `RecipeLibrary`.
- **Services (`lib/services/`):** `AuthService` (Firebase Auth), `FirestoreService` (Cloud Firestore CRUD & streams), and `TranslationService` (live translation with auto-detect & fallback).
- **ViewModels (`lib/viewmodels/`):** `ThemeViewModel`, `AppViewModel`, `AuthViewModel`, `ExploreViewModel`, `TripNotesViewModel`, `QuizViewModel`, and `BudgetViewModel`.
- **Views & Widgets (`lib/screens/`, `lib/widgets/`):** UI screens connected via `context.watch` / `context.read`, plus reusable components (`AppNetworkImage`, `FlippablePostcard`, `RecipeSection`, `showSpinGlobeModal`).

---

## 🛠️ Tech Stack & Packages

- **Framework & Language:** Flutter, Dart (`^3.13.3`)
- **State Management:** `provider: ^6.1.6`
- **Backend:** `firebase_core: ^5.0.0`, `firebase_auth: ^7.0.0`, `cloud_firestore: ^7.0.0`
- **Features:** `flutter_tts: ^4.2.5`, `image_picker: ^1.2.4`, `url_launcher: ^6.3.0`
- **External APIs:** Public Google Translate `gtx` endpoint (with MyMemory API fallback) and Google Maps search URLs

---

## 🚀 Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/zuhaishtiaq2006-svg/CulturePop.git
   cd CulturePop
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Ensure `android/app/google-services.json` is configured for your Firebase project.
4. Run the app:
   ```bash
   flutter run
   ```
