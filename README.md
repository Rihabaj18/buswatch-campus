# buswatch_campus

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# BusWatch Campus

Application Flutter de suivi collaboratif des bus universitaires (ESTN, ILCS S3, module Développement Mobile).

## Fonctionnalités
- 4 lignes de bus (5 à 7 arrêts chacune) dans une base locale SQLite
- Recherche par ligne ou par arrêt, derniers signalements
- Détail d'une ligne : arrêts ordonnés, position du dernier bus, ETA
- Signalement rapide : ligne, arrêt, état, affluence (1 à 3)
- Anti-spam : 2 minutes entre deux signalements sur une même ligne

## Répartition du travail
| Membre    | Branche | Réalisations |
|-----------|---|---|
| [RIHAB]   | feat/data-sqlite | Projet, dépôt, modèles, base SQLite, données initiales, repository, anti-spam |
| [RIM]     | feat/report-form | Calcul d'ETA, formulaire de signalement, tests, APK |
| [WIJDANE] | feat/ui-home | Accueil, recherche, détail de ligne, widgets, thème |

## Organisation du code
- lib/models : BusLine, BusStop, Report
- lib/data : DbHelper, DemoSeeder, BusRepository
- lib/services : EtaCalculator, AntiSpam
- lib/screens et lib/widgets : interface

## Packages
sqflite, path, intl

## Lancer l'application (téléphone ou émulateur Android)
    flutter pub get
    flutter run

## Tests et APK
    flutter test
    flutter build apk --release

APK généré : build/app/outputs/flutter-apk/app-release.apk

