# SYSTÈME DE DÉTECTION DE GAZ IoT
## Analyse Complète du Projet

---

## 1. PROBLÈME ET SOLUTION

### 1.1 Problème
- Les fuites de gaz sont dangereuses
- Risque d'explosion ou d'intoxication
- Besoin de détection automatique et rapide
- Nécessité d'actionner une vanne pour couper le gaz

### 1.2 Solution
- Système IoT avec ESP32 et capteur MQ-2
- Détection en temps réel du gaz
- Contrôle automatique de vanne via servomoteur
- Application mobile pour surveillance
- Alertes en cas de danger

---

## 2. ARCHITECTURE GLOBALE

```
┌─────────────────────────────────────────────────────────┐
│                    SYSTÈME IoT                        │
├─────────────────────────────────────────────────────────┤
│                                                         │
│   ┌──────────────┐         ┌──────────────────────┐   │
│   │  CAPTEUR    │         │     SERVOMOTEUR      │   │
│   │   MQ-2      │────────▶│   (Vanne de gaz)      │   │
│   │ (Gaz)       │         │                      │   │
│   └──────────────┘         └──────────────────────┘   │
│          │                           │                 │
│          ▼                           ▼                 │
│   ┌─────────────────────────────────────────┐        │
│   │              ESP32                       │        │
│   │  - WiFi                                 │        │
│   │  - Serveur HTTP                         │        │
│   │  - Contrôle                            │        │
│   └─────────────────────────────────────────┘        │
│          │                                        │
│          │ WiFi (HTTP)                             │
│          ▼                                        │
│   ┌─────────────────────────────────────────┐        │
│   │      APPLICATION FLUTTER                │        │
│   │  - Interface utilisateur               │        │
│   │  - Affichage temps réel              │        │
│   │  - Contrôle vanne                    │        │
│   └─────────────────────────────────────────┘        │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## 3. FONCTIONNEMENT (FLUX DES DONNÉES)

### 3.1 Flux des Données

```
1. LECTURE DU CAPTEUR
   Capteur MQ-2 → ESP32 (ADC) → Valeur gaz

2. ENVOI VERS L'APP
   ESP32 (serveur HTTP) → WiFi → App Flutter (GET /data)

3. CONTRÔLE DE LA VANNE
   App Flutter → WiFi → ESP32 (serveur HTTP) → Servomoteur

4. RÉPONSE
   Servomoteur → ESP32 → WiFi → App Flutter (Confirmation)
```

### 3.2 Scénarios de Fonctionnement

#### Cas Normal:
-Valeur gaz < 300: État NORMAL (Vert)
-Pas d'action nécessaire

#### Cas Danger:
- Valeur gaz ≥ 300: État DANGER (Rouge)
- Alerte affichée
- Possibilité d'ouvrir/fermer la vanne

---

## 4. COMPOSANTS UTILISÉS

### 4.1 ESP32
- Microcontrôleur WiFi et Bluetooth
- Convertisseur ADC (pour le capteurs)
- GPIO pour servomoteur

### 4.2 Capteur MQ-2
- Détection: GPL, propane, hydrogène, fumée
- Tension: 5V
- Sortie: Analogique

### 4.3 Servomoteur SG90
- Rotation: 0° à 180°
- Contrôle: Signal PWM
- Alimentation: 5V

### 4.4 Application Flutter
- Interface moderne
- Communication HTTP
- Graphiques

---

## 5. TABLEAU RÉCAPITULATIF

| Élément | Rôle | Communication |
|--------|------|----------------|
| MQ-2 | Détecter le gaz | Analogique → ADC |
| ESP32 | Traitement | WiFi (HTTP) |
| Servomoteur |_ACTIONNER la vanne | PWM |
| App Flutter | Interface user | HTTP GET/POST |

---

## 6.ADRESSES API

| Route | Méthode | Description | Exemple |
|-------|---------|-------------|---------|
| /data | GET |Valeur du gaz | /data |
| /system | GET/POST | ON/OFF système | /system?state=on |
| /servo | GET/POST | Ouvrir/Fermer vanne | /servo?action=open |

---

## 7. CONCLUSION

Ce sistema offre:
- Détection continue du gaz
- Interface mobile moderne
- Contrôle à distance de la vanne
- Alertes en temps réel
- Solution complète et professionnelle
