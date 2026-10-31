# 🏠 MEMOIRE TECHNIQUE & REGISTRE DU PROJET SAFEHOME

> **Document de référence & Synthèse consolidée**  
> **Auteur :** Équipe SafeHome (Backend & Lead Architecture)  
> **Date de consolidation :** Octobre 2026  
> **Version :** 1.0.0 - Production Ready  

---

## 📌 1. Vue d'Ensemble & Architecture Globale

Le projet **SafeHome** repose sur une architecture moderne de **Jumeau Numérique Domotique (Digital Twin)** distribuée en 3 blocs communicants :

```
      ┌────────────────────────────────────────────────────────┐
      │             APPLICATION MOBILE FLUTTER                 │
      │        (Télécommande & Dashboard Utilisateur)          │
      └───────────────────────────┬────────────────────────────┘
                                  │ HTTPS / REST (Stateless JWT)
                                  ▼
      ┌────────────────────────────────────────────────────────┐
      │              BACKEND SPRING BOOT (Render)              │
      │           (Hub Central, Sécurité & Logique)            │
      └─────────────┬───────────────────────────┬──────────────┘
                    │ JDBC (Pool SSL)           │ MQTT (Paho / Spring Int.)
                    ▼                           ▼
      ┌───────────────────────────┐   ┌────────────────────────┐
      │   POSTGRESQL (Neon DB)    │   │  BROKER IOT (HiveMQ)   │
      │   Persistance des états   │   │  Topics safehome_...   │
      └───────────────────────────┘   └───────────┬────────────┘
                                                  │ MQTT / WebSockets (WSS)
                                                  ▼
                                      ┌────────────────────────┐
                                      │    MAQUETTE 3D WEB     │
                                      │   (Jumeau Numérique)   │
                                      └────────────────────────┘
```

---

## 🛠️ 2. Récapitulatif Exhaustif de ce qui est Fait et Fonctionnel

### A. Persistance & Données (PostgreSQL / Neon DB)
- **Modèle de données complet** :
  - `User` : Authentification, rôle unique `ROLE_USER`.
  - `Device` : 11 équipements catégorisés dans les 4 pièces du cahier des charges (`ZoneType` : `SALON`, `CUISINE`, `CHAMBRE`, `GARAGE`) avec typage strict (`DeviceType` : `LIGHT`, `LOCK`, `SHUTTER`, `THERMOSTAT`, `SMOKE_SENSOR`, `WATER_LEAK`, `PIR`).
  - `Alert` : Incidents de sécurité horodatés avec criticité (`INFO`, `WARNING`, `CRITICAL`) et statut d'acquittement (`resolved`).
  - `AuditLog` : Traçabilité inaltérable de chaque action (connexion, ordre MQTT, simulation, urgence, scénario).
  - `Routine` : Programmation temporelle (`TriggerType.TIME`) et routines prédéfinies.
- **Initialisation automatique au boot (`DataInitializer`)** :
  - Création du compte utilisateur : `user@safehome.com` / `user123`.
  - Amorçage des 11 équipements avec leurs états initiaux réalistes (ex: volet à 0%, serrures verrouillées, lampes éteintes).

### B. Sécurité & Authentification JWT
- Authentification Stateless via **HMAC-SHA256**.
- Filtre HTTP `JwtAuthenticationFilter` vérifiant le header `Authorization: Bearer <token>`.
- Chiffrement fort des mots de passe avec **BCrypt**.
- Gestion CORS universelle (`*` par pattern) pour autoriser à la fois l'application Flutter et la maquette 3D Web.

### C. Passerelle IoT Bidirectionnelle (HiveMQ MQTT)
- **Sortant (`/set`)** : Quand l'utilisateur commande un équipement ou active un scénario, le backend publie sur :  
  `safehome_charo_x789/home/{zone}/{device}/set`
- **Entrant (`/status`)** : Le backend écoute en continu :  
  `safehome_charo_x789/home/+/+/status`  
  Toute interaction ou incident déclenché dans la maquette 3D met à jour la BDD Neon en temps réel.
- **Alarme Générale** : Canal d'urgence dédié sur `safehome_charo_x789/home/security/alarm`.

### D. Scénarios 1-Clic & Routines Programmées
- 3 grands modes automatiques programmés :
  - **`DEPART_ABSENCE`** : Extinction globale des lampes, verrouillage du garage et des serrures, volets fermés (0%), armement des capteurs PIR.
  - **`NUIT`** : Éteint le salon et la cuisine, verrouille les accès, baisse la température de consigne.
  - **`SECURITE_INCENDIE`** : Procédure d'urgence pour évacuation (ouverture à 100% de tous les volets roulants, déverrouillage des issues).
- Exécution planifiée avec `@Scheduled` (routine de nuit active chaque soir à 22h00).

### E. Documentation Interactive Swagger UI & OpenAPI 3
- Intégration complète de SpringDoc OpenAPI 3.
- Cadenas d'authentification Bearer JWT opérationnel dans l'interface.
- URLs accessibles en local et sur Render :
  - `/swagger-ui/index.html`
  - `/v3/api-docs`

### F. Déploiement Cloud (Docker & Render)
- `Dockerfile` multi-stage optimisé (Maven 3.9 + Alpine Temurin 21) avec limite de RAM JVM (`-Xmx384m`) pour le plan gratuit 512 Mo.
- Fichiers de configuration prêts pour Render :
  - `render.yaml` (Blueprint automatique)
  - `RENDER_ENV.txt` (Variables préremplies pour import Bulk Edit)

---

## 📱 3. Stratégie d'Intégration Frontend Flutter

Pour répondre précisément à tes questions :
1. **Faut-il créer des DTOs / Modèles côté Flutter ?** ➔ **OUI, ABSOLUMENT.**
2. **Comment gérer le routage ?** ➔ **OUI, un routeur centralisé (GoRouter ou Named Routes).**

Voici la méthode standard, propre et professionnelle recommandée pour Flutter :

---

### Étape 1 : Les Modèles Dart (Réplique exacte de nos DTOs Backend)

Côté Flutter, on crée des classes de données (modèles) dans `lib/models/` qui correspondent champ par champ aux JSONs reçus du backend :

#### Exemple 1 : Le Modèle Équipement (`DeviceModel.dart`)
```dart
enum ZoneType { SALON, CUISINE, CHAMBRE, GARAGE }
enum DeviceType { LIGHT, LOCK, SHUTTER, THERMOSTAT, SMOKE_SENSOR, WATER_LEAK, PIR }

class DeviceModel {
  final int id;
  final String name;
  final ZoneType zone;
  final DeviceType type;
  final String state;
  final double? value;
  final bool online;

  DeviceModel({
    required this.id,
    required this.name,
    required this.zone,
    required this.type,
    required this.state,
    this.value,
    required this.online,
  });

  // Factory pour désérialiser le JSON du backend en objet Dart typé
  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'],
      name: json['name'],
      zone: ZoneType.values.byName(json['zone']),
      type: DeviceType.values.byName(json['type']),
      state: json['state'],
      value: json['value'] != null ? (json['value'] as num).toDouble() : null,
      online: json['online'] ?? true,
    );
  }
}
```

#### Exemple 2 : Le Modèle Alerte (`AlertModel.dart`)
```dart
enum AlertSeverity { INFO, WARNING, CRITICAL }

class AlertModel {
  final int id;
  final String zone;
  final AlertSeverity severity;
  final String message;
  final bool resolved;
  final DateTime createdAt;

  AlertModel({
    required this.id,
    required this.zone,
    required this.severity,
    required this.message,
    required this.resolved,
    required this.createdAt,
  });

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: json['id'],
      zone: json['zone'],
      severity: AlertSeverity.values.byName(json['severity']),
      message: json['message'],
      resolved: json['resolved'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
```

---

### Étape 2 : Le Client HTTP & l'Injection du Token JWT (`ApiService.dart`)

On utilise le package **`dio`** (ou `http`) combiné à **`flutter_secure_storage`** pour conserver le token :

```dart
class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: "https://<ton-service-render>.onrender.com/api", // Ou http://localhost:8081/api en local
    connectTimeout: const Duration(seconds: 10),
  ));

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiService() {
    // Intercepteur automatique qui injecte le Token JWT à chaque requête
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'jwt_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
          // Token expiré : redirection vers l'écran de Login
        }
        return handler.next(e);
      },
    ));
  }

  // Exemple : Récupérer tous les équipements
  Future<List<DeviceModel>> getDevices() async {
    final response = await _dio.get('/devices');
    return (response.data as List).map((json) => DeviceModel.fromJson(json)).toList();
  }

  // Exemple : Envoyer une commande
  Future<DeviceModel> sendCommand(int deviceId, String action, double? value) async {
    final response = await _dio.post('/devices/$deviceId/command', data: {
      'action': action,
      'value': value,
    });
    return DeviceModel.fromJson(response.data);
  }
}
```

---

### Étape 3 : Le Routage Flutter (Navigation Déclarative)

On met en place un routeur centralisé (par exemple avec **`go_router`**) structuré autour des 4 écrans :

```
/login                 ➔ Écran d'authentification
/home                  ➔ Shell avec BottomNavigationBar contenant :
   ├── /devices        ➔ Écran 1 : Dashboard & Contrôle des pièces
   ├── /security       ➔ Écran 2 : Centre d'Alertes & Urgence SOS
   ├── /routines       ➔ Écran 3 : Modes 1-Clic & Scénarios
   └── /audit          ➔ Écran 4 : Historique d'Audit & Déconnexion
```

---

## 🚀 4. Arborescence Recommandée pour le Projet Flutter

```
safe_home/
├── lib/
│   ├── config/              # Constantes d'API, Thèmes (Dark/Light), Couleurs
│   ├── core/                # Client Dio, Stockage sécurisé du JWT, Intercepteurs
│   ├── models/              # DTOs convertis en classes Dart (Device, Alert, Routine, Audit, User)
│   ├── providers/           # Gestion d'état (Riverpod, Provider ou Bloc)
│   ├── repositories/        # Appels API vers le backend Spring Boot
│   ├── routes/              # Configuration des routes de navigation (GoRouter)
│   ├── screens/             # Les 4 Écrans du Cahier des Charges :
│   │   ├── auth/            # Écran de Connexion
│   │   ├── dashboard/       # Écran 1 : Équipements par zone (Salon, Cuisine, etc.)
│   │   ├── security/        # Écran 2 : Alertes temps réel & Bouton SOS
│   │   ├── routines/        # Écran 3 : Modes 1-Clic (Nuit, Départ, etc.)
│   │   └── audit/           # Écran 4 : Journal d'Audit & Profil
│   ├── widgets/             # Composants réutilisables (LightSwitchCard, ShutterSlider, etc.)
│   └── main.dart            # Point d'entrée de l'application mobile
```

---

## ✅ 5. Synthèse & Prochaine Action

Le backend est **100 % complet, testable sur Swagger UI et prêt pour le déploiement Render**.  
Nous disposons désormais de ce mémoire technique pour guider chaque étape du développement Flutter sans jamais avoir à réanalyser le code existant !
