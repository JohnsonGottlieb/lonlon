# Lônlon

Application mobile de rencontres développée avec **Flutter** et **Firebase**.

## Fonctionnalités

- Inscription et connexion (Firebase Auth, vérification e-mail)
- Questionnaire de profil (photos, centres d'intérêt, intentions, habitudes, etc.)
- Géolocalisation (Geolocator) enregistrée dans Firestore
- Découverte de profils, likes et matchs
- Messagerie entre utilisateurs
- Notifications push (FCM) et notifications locales

## Stack technique

| Couche | Technologies |
|--------|----------------|
| Mobile | Flutter, Dart |
| Backend | Firebase Auth, Cloud Firestore, Realtime Database, Storage |
| Notifications | Firebase Cloud Messaging, flutter_local_notifications |

## Prérequis

- [Flutter](https://flutter.dev/) SDK ^3.7
- Un projet Firebase configuré (`flutterfire configure` pour régénérer `lib/firebase_options.dart`)

## Installation

```bash
git clone https://github.com/JohnsonGottlieb/lonlon.git
cd lonlon
flutter pub get
flutter run
```

## Structure

- `lib/main.dart` — point d'entrée et initialisation Firebase
- `lib/connection.dart` — écran d'accueil et authentification
- `lib/acceuil.dart` — navigation principale (accueil, rencontres, messages, profil)
- `lib/` — écrans d'onboarding et de configuration du profil

## Auteur

**Jeremiah Assiba Gottlieb Johnson** — étudiant L3 Informatique, UCAO-UUT (Lomé, Togo)

- Portfolio : [johnsongottlieb.github.io/Portfolio.io](https://johnsongottlieb.github.io/Portfolio.io/)
- GitHub : [@JohnsonGottlieb](https://github.com/JohnsonGottlieb)
