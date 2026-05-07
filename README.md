# SYSTÈME DE DÉTECTION DE GAZ IoT
## Complete Project - ESP32 + Flutter

---

## 📁 STRUCTURE DU PROJET

```
Nouveau dossier/
│
├── 01_ANALYSE.md              # Analyse complète du système
│
├── README.md                  # Ce fichier
│
├── TODO.md                   # Plan de travail
│
├── ESP32/
│   └── gas_detector_esp32.ino  # Code Arduino ESP32
│
├── Flutter/
│   ├── pubspec.yaml          # Dépendances Flutter
│   └── lib/
│       └── main.dart        # Application principale
│
└── Documentation/
    ├── diagramme.txt         # Diagramme de communication
    ├── tests.md             # Guide de tests
    ├── rapport.md           # Rapport du projet
    └── presentation.md      # Plan PowerPoint
```

---

## 🚀 DÉMARRAGE RAPIDE

### 1. ESP32

1. Ouvrir Arduino IDE
2. Installer bibliothèque ESP32
3. Ouvrir `ESP32/gas_detector_esp32.ino`
4. Modifier SSID et mot de passe WiFi
5. Téléverser vers ESP32
6. Ouvrir moniteur série (115200 baud)
7. Noter l'adresse IP affichée

### 2. Flutter

1. Créer projet: `flutter create gas_detector_app`
2. Copier `pubspec.yaml` et `lib/main.dart`
3. Modifier IP de l'ESP32 dans le code
4. Compiler: `flutter run`

### 3. Connexion

- ESP32 et téléphone sur même WiFi
- Adresse IP: `http://192.168.1.100/`

---

## 🔧 CONFIGURATION

### Variables à modifier

**ESP32 (gas_detector_esp32.ino):**
```cpp
const char* ssid = "VOTRE_WIFI_SSID";
const char* password = "VOTRE_MOT_DE_PASSE";
```

**Flutter (main.dart):**
```dart
const String ESP32_IP = "192.168.1.100";
```

---

## 📡 ROUTES API

| Route | Description | Exemple |
|------|-------------|---------|
| /data | Valeur gaz | `http://IP/data` |
| /system | ON/OFF | `http://IP/system?state=on` |
| /servo | Vanne | `http://IP/servo?action=open` |

---

## 🎨 FONCTIONNALITÉS

### ESP32
- ✅ Connexion WiFi
- ✅ Lecture MQ-2
- ✅ Serveur HTTP
- ✅ API REST
- ✅ Contrôle servomoteur

### Flutter
- ✅ Interface moderne
- ✅ Affichage temps réel
- ✅ Statut couleur
- ✅ Boutons contrôle
- ✅ Graphique historique
- ✅ Mode sombre
- ✅ Auto-refresh 2s
- ✅ Gestion erreurs

---

## 🛠️ DÉPannage

### ESP32 ne connecte pas
- Vérifier SSID/mot de passe
- Vérifier signal WiFi
- Redémarrer ESP32

### App ne se connecte pas
- Vérifier IP dans le code
- Vérifier même WiFi
- Vérifier pare-feu

### Valeur toujours 0
- Vérifier câblage
- Vérifier broche ADC
- Tester avec multimètre

---

## 📄 LICENCE

 Projet éducatif - 2024

---

## 📞 SUPPORT

Pour toute question, consulter la documentation dans `/Documentation`
