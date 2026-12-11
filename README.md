# 🖥️ NetMonitor — Tableau de Bord de Supervision Réseau & Serveurs (Flutter)

**NetMonitor** est une application multiplateforme développée en **Flutter** permettant de superviser en temps réel l'état de plusieurs centres de données (CPU, RAM, température, alertes de sécurité). 

Ce projet individuel intègre l'ensemble des modules étudiés dans le cours (Groupes 1 à 5) ainsi que les ateliers pratiques (UI Responsive, Authentification 2FA, Résilience hors-ligne et Sécurité).

---

## 📋 Couverture Pédagogique (Groupes 1 à 5 & Ateliers)

| Module / Groupe | Concepts Implémentés | Fichiers Clés |
| :--- | :--- | :--- |
| **Groupe 1 : Fondamentaux UI** | • Widgets `StatelessWidget` & `StatefulWidget`<br>• Mise en page : `Scaffold`, `Row`, `Column`, `Expanded`, `Stack`<br>• Grilles et listes adaptatives : `LayoutBuilder`, `GridView`, `ListView` | `lib/screens/dashboard_screen.dart`<br>`lib/widgets/stat_card.dart` |
| **Groupe 2 : État Local & Saisies** | • Validation de formulaires avec `GlobalKey<FormState>`<br>• Contrôleurs de saisie `TextEditingController`<br>• État local via `setState()` (affichage/masquage du mot de passe)<br>• Gestes : `Dismissible` (balayage pour supprimer une alerte) | `lib/screens/login_screen.dart`<br>`lib/screens/dashboard_screen.dart` |
| **Groupe 3 : Navigation & Routage** | • Navigation par routes nommées (`Navigator.pushNamed` / `pop`)<br>• Passage d'arguments typés (`ServerModel`) entre écrans<br>• Onglets dynamiques : `DefaultTabController`, `TabBar`, `TabBarView`<br>• Garde de navigation réactive (`Login` → `2FA` → `Dashboard`) | `lib/main.dart`<br>`lib/screens/detail_screen.dart`<br>`lib/screens/dashboard_screen.dart` |
| **Groupe 4 : API REST & Persistance** | • Client HTTP **Dio** avec intercepteur de logs et d'en-têtes<br>• Modélisation JSON (`factory ServerModel.fromJson()` / `toJson()`)<br>• État global réactif avec **Provider** (`ChangeNotifier`)<br>• Persistance locale hors-ligne via `shared_preferences`<br>• Stockage sécurisé du jeton JWT via `flutter_secure_storage` | `lib/models/server_model.dart`<br>`lib/services/api_service.dart`<br>`lib/services/storage_service.dart`<br>`lib/providers/app_provider.dart` |
| **Groupe 5 : Tests & Déploiement** | • Tests Unitaires (validation du parsing JSON `ServerModel`)<br>• Tests Widgets (parcours complet Login → Vérification 2FA)<br>• Débogage via Hot Reload / Hot Restart & Logs Dio<br>• Compilation Web / PWA (`flutter build web`) | `test/widget_test.dart`<br>`pubspec.yaml` |

---

## 🌐 Fonctionnement de l'API Live & de la Résilience Hors-Ligne

### 1. Récupération de Télémétrie en Temps Réel (`ApiService`)
* L'application interroge l'API REST publique **Open-Meteo** (`GET /v1/forecast`) via le client **Dio** pour 5 nœuds d'infrastructure répartis dans le monde (`DC-TUNIS-01`, `DC-PARIS-02`, `DC-FRANKFURT-03`, `DC-LONDON-04`, `DC-NEWYORK-05`).
* Les données météorologiques réelles de chaque ville (température et vitesse du vent) sont combinées à des variations dynamiques pour calculer en temps réel la **charge CPU**, l'**utilisation RAM** et l'état du serveur (`online` ou `warning`).
* Un `Timer` dans `AppProvider` actualise automatiquement les métriques toutes les **8 secondes**.
* Un **intercepteur Dio** journalise chaque requête et réponse dans la console tout en injectant le jeton d'authentification sans jamais exposer les mots de passe en clair.

### 2. Mode Hors-Ligne & Cache Local (`StorageService`)
* À chaque appel API réussi, la liste complète des serveurs est sérialisée en JSON et sauvegardée localement dans **`SharedPreferences`**.
* En cas de coupure réseau (ou en activant l'interrupteur **"Simulate Offline"** dans la barre supérieure), `ApiService` bascule automatiquement sur le cache local et affiche une bannière orange : **`OFFLINE MODE: Displaying locally cached server data`**.

---

## 🔐 Stockage & Sécurité des Données (`StorageService`)

L'application sépare les données sensibles des données de cache applicatif conformément aux bonnes pratiques de sécurité (Atelier 04) :

| Type de Donnée | Package de Stockage | Emplacement Physique | Justification |
| :--- | :--- | :--- | :--- |
| **Jeton JWT d'Authentification**<br>(`auth_jwt_token`) | `flutter_secure_storage` | • **Web :** `localStorage` chiffré via Web Crypto API (`FlutterSecureStorage`)<br>• **Android :** Android Keystore<br>• **iOS :** Apple Keychain | **Sécurité :** Les jetons de session sensibles ne doivent jamais être stockés en texte clair. |
| **Cache des Serveurs**<br>(`cached_servers_list`) | `shared_preferences` | • **Web :** `localStorage` (clé `flutter.cached_servers_list`)<br>• **Android :** Fichier XML dans le sandbox de l'application<br>• **iOS :** `NSUserDefaults` | **Résilience Hors-Ligne :** Données JSON non sensibles sauvegardées après chaque appel API réussi pour permettre la consultation hors connexion. |

---

## 🗂️ Architecture du Projet

```text
net_monitor/
├── lib/
│   ├── main.dart                  # Point d'entrée, Thème Material 3, Routes & Garde Auth
│   ├── models/
│   │   └── server_model.dart      # Modèle de données + fromJson() / toJson()
│   ├── providers/
│   │   └── app_provider.dart      # État global (AuthState, Timer temps réel, Serveurs)
│   ├── screens/
│   │   ├── login_screen.dart      # Formulaire Connexion + Validation PIN 2FA
│   │   ├── dashboard_screen.dart  # Tableau de bord responsive + Onglets Serveurs/Alertes
│   │   └── detail_screen.dart     # Vue détaillée d'un serveur via arguments de route
│   ├── services/
│   │   ├── api_service.dart       # Requêtes REST Dio + Intercepteur + Fallback cache
│   │   └── storage_service.dart   # flutter_secure_storage (JWT) + shared_preferences
│   └── widgets/
│       └── stat_card.dart         # Composant réutilisable avec jauges de progression
└── test/
    └── widget_test.dart           # Tests unitaires et tests widgets automatisés
```

---

## 🚀 Comment Lancer le Projet

### Prérequis
* **Flutter SDK** (version stable 3.x+)
* Un navigateur web (Chrome/Edge) ou **GitHub Codespaces**

### 1. Installation des dépendances
```bash
cd net_monitor
flutter pub get
```

### 2. Lancer l'application (Mode Développement / Web)
```bash
flutter run -d web-server --web-port 8080
```
* **Identifiants de test :**
  * **Email :** `admin@netmonitor.io` 
  * **Mot de passe :** `***********` 
  * **Code PIN 2FA :** `****`

### 3. Exécuter les Tests Automatisés (Groupe 5)
```bash
flutter test
```

### 4. Générer le Build de Production Web / PWA
```bash
flutter build web
```
Le bundle prêt au déploiement est généré dans le dossier `build/web/`.
