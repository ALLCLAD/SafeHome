# SafeHome — Maquette 3D (jumeau numérique)

Maison connectée en 3D (React 19 + React Three Fiber + Zustand) reliée au backend Spring Boot
par le broker **HiveMQ** (MQTT sur WebSocket).

```bash
npm install
npm run dev      # http://localhost:5173
npm run build    # vérification TypeScript + build de production
```

## Communication avec le backend (MQTT)

Le préfixe par défaut est `safehome_charo_x789`. Il doit être identique à `MQTT_TOPIC_PREFIX` côté backend.
Il se modifie dans les réglages (icône ⚙ en haut à droite).

| Sens | Topic | Rôle |
| --- | --- | --- |
| Backend → Maquette | `{prefix}/home/{zone}/{device}/set` | Ordres (Flutter / API), scénarios, incidents simulés |
| Maquette → Backend | `{prefix}/home/{zone}/{device}/status` | État réel de l'équipement, persisté en BDD |
| Backend → Maquette | `{prefix}/home/security/alarm` | Bouton d'urgence : verrouillage général et sirène 3D |
| Les deux | `{prefix}/home/scenarios/active` | Scénario 1-clic activé |
| Maquette → Backend | `{prefix}/home/system/sync/status` | À la connexion : le backend republie l'état des actionneurs |

Zones : `salon`, `cuisine`, `chambre`, `garage`.
Équipements : `light`, `door`, `thermostat`, `shutter`, `window`, `pir`, `smoke`, `water`.

Les payloads `/status` reprennent le format stocké en base, par exemple
`{"state":"ON","brightness":80}`, `{"state":"LOCKED","open":false}`, `{"position":40}`,
`{"alert":true,"ppm":560}` ou `{"leak_detected":true}`. Les ordres `/set` acceptent du JSON ou une commande brute
(`ON`, `OPEN`, `LOCKED`, `50`…).

Le mode **Simulation locale** (dans les réglages) coupe toute communication. Il sert aux démonstrations hors ligne.

## Déploiement sur Vercel

1. Sur Vercel, cliquer sur **Add New > Project** et importer le dépôt GitHub `SafeHome`.
2. Dans **Root Directory**, choisir `Maquette/safe_home_3d`. Le framework (Vite), la commande de build et le
   dossier `dist` sont déjà fixés par `vercel.json`.
3. Dans **Environment Variables**, renseigner les variables de `.env.example`, en particulier `VITE_API_URL`
   avec l'URL réelle du service Render (visible sur le tableau de bord Render).
4. Cliquer sur **Deploy**. Chaque push sur `main` redéploie ensuite automatiquement.

Ces variables sont publiques (intégrées au JavaScript). Elles servent uniquement de valeurs par défaut :
le broker, le préfixe et l'URL de l'API restent modifiables dans les réglages ⚙ de la maquette.

En haut à gauche, la maquette affiche deux voyants : la liaison **HiveMQ** et l'état de l'**API Render**.
Le plan gratuit de Render met l'API en veille après 15 min. Pendant la veille, l'API n'écoute plus MQTT.
La maquette la réveille donc à l'ouverture (environ 1 min, voyant « réveil »), puis l'interroge toutes les
10 min tant que l'onglet est ouvert. Une fois l'API en ligne, la maquette lui redemande l'état des équipements.

## Tester avec Swagger (en attendant l'application Flutter)

Ouvrir la maquette dans un onglet et Swagger dans un autre : `https://<service>.onrender.com/swagger-ui/index.html`
(lien direct dans les réglages ⚙ de la maquette).

1. `POST /api/auth/login` avec `{"email":"user@safehome.com","password":"user123"}`, puis copier le token
   dans **Authorize** (le cadenas).
2. `GET /api/devices` pour relever les identifiants des équipements.
3. Piloter depuis Swagger et observer la maquette :

| Endpoint | Corps | Effet dans la maquette |
| --- | --- | --- |
| `POST /api/devices/{id}/command` (Lumière Salon) | `{"command":"{\"state\":\"ON\",\"brightness\":90}"}` | Le salon s'allume |
| `POST /api/devices/{id}/command` (Porte de Garage) | `{"command":"OPEN"}` | La porte de garage s'enroule |
| `POST /api/devices/{id}/command` (Volet Chambre) | `{"command":"{\"position\":30}"}` | Le volet descend à 30 % |
| `POST /api/devices/{id}/command` (Thermostat) | `{"command":"{\"target_temp\":23.5}"}` | La consigne passe à 23,5 °C |
| `POST /api/routines/scenarios/{scenario}/trigger` | aucun (`DEPART_ABSENCE`, `NUIT` ou `SECURITE_INCENDIE` dans l'URL) | Le scénario s'exécute sur toute la maison |
| `POST /api/alerts/simulate` | `{"zone":"CUISINE","severity":"CRITICAL","message":"Fumée détectée"}` | Incendie en cuisine, puis scénario Sécurité Incendie |
| `POST /api/alerts/emergency` | aucun | Sirène, portes verrouillées, volet baissé |

4. Dans l'autre sens, un incident déclenché depuis la maquette (onglet **Simulation**) apparaît dans
   `GET /api/alerts/active`. Les états remontés sont visibles dans `GET /api/devices`.

## Interface

- **En haut** : état de la liaison HiveMQ, badge de sécurité global, bascule jour/nuit, étiquettes, réglages.
- **À gauche** (repliable) : pilotage des équipements par pièce, synchronisé avec la caméra.
- **À droite** (repliable) : scénarios 1-clic, bouton d'urgence, simulation d'incidents, journal filtrable.
- **En bas** : vues caméra prédéfinies. Un clic sur une pièce ou sur son étiquette la cadre.

## Performances

- Rendu à la demande (`frameloop="demand"`) : aucune image n'est calculée au repos. Chaque animation demande
  ses images (voir `useDamped` et `useContinuous` dans `src/scene/fx.ts`).
- Murs, sols, mobilier et jardin sont fusionnés en une seule géométrie à couleurs par sommet
  (`src/scene/houseModel.ts`), soit un seul appel de dessin.
- Seul le soleil ou la lune projette des ombres. Les lampes n'en projettent pas : chacune coûterait 6 rendus
  supplémentaires.
- Le nombre de lumières est fixe (intensité 0 au repos). Ajouter ou retirer une lumière forcerait la
  recompilation de tous les shaders.
- Les publications `/status` sont regroupées par équipement (120 ms), ce qui évite de saturer le broker
  pendant qu'on fait glisser un curseur.
