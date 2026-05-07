# RAPPORT DU PROJET
## Système de Détection de Gaz IoT avec ESP32 et Flutter

---

## 1. INTRODUCTION

Ce rapport présente le développement d'un système complet de détection de gaz IoT. Ce projet combine l'électronique (ESP32, capteurs) avec une application mobile moderne (Flutter). L'objectif était de créer un système capable de détecter les fuites de gaz et de contrôler une vanne à distance via une application mobile.

Le système est conçu pour être:- ** Temps réel:** Détection continue du gaz
- ** Connecté:** Communication WiFi
- **Contrôlable:** Interface mobile
- **Autonome:** Réponses locales

---

## 2. PROBLÉMATIQUE

### 2.1 Contexte
Les fuites de gaz représentent un danger majeur dans les maisons et les industries. Chaque année, de nombreux accidents sont caused par des fuites de gaz naturel ou de propane. Les conséquences peuvent être graves:- Incendies- Explosions- Intoxications au monoxyde de carbone

### 2.2 Problèmes existants
Les systèmes de détection traditionnels ont des limites:1. **Pas de surveillance à distance:** Il faut être physiquement présent
2. **Alertes limitées:** souvent seulement sonores3. **Pas de contrôle:** Impossible d'actionner une vanne à distance
4. **Interfaces obsolètes:** Design ancien, peu intuitif

### 2.3 Besoins identifiés
Notre projet répond aux besoins suivants:- Surveillance continue via application mobile
- Alertes visuelles en temps réel
- Contrôle d'une vanne de gaz à distance
- Interface moderne et intuitive- Historique des mesures

---

## 3. SOLUTION

### 3.1 Architecture
Nous avons proposé une architecture IoT avec:

**Composants physiques:**
- ESP32 comme contrôleur principal- Capteur MQ-2 pour la détection de gaz
- Servomoteur SG90 pour contrôler la vanne- Alimentation 5V

**Composants logiciels:**
- Serveur HTTP sur ESP32- Application Flutter mobile
- Communication HTTP/JSON

### 3.2 Fonctionnalitésimplémentées

**Détection de gaz:**
- Lecture continue du capteurs MQ-2
- Comparaison avec un seuil de danger (300)
- Retour d'état NORMAL ou DANGER

**Contrôle système:**
- Route /system pour allumer/éteindre
- Gestion de l'état global

**Contrôle vanne:**
- Route /servo avec actions open/close
- Rotation servomoteur 0°-90°

**Application mobile:**
- Affichage valeur gaz en temps réel
- Statut avec code couleur
- Boutons de contrôle
- Graphique historique
- Mode sombre

### 3.3 Communication
Le système utilise le protocole HTTP sur le réseau WiFi local. Les requêtes sont de type GET simples, sans authentification pour simplifier l'implémentation.

---

## 4. RÉSULTATS

### 4.1 Résultats obtenus
Le système fonctionne comme prévu:

| Fonctionnalité | Statut | Détails |
|----------------|--------|---------|
| Lecture gaz | ✅ OK | Valeurs 0-4095 selon concentration |
| Détection danger | ✅ OK | Seuil ≥ 300 fonctionne |
| Serveur HTTP | ✅ OK | Routes fonctionnelles |
| Contrôle servomoteur | ✅ OK | Rotation 0°-90° |
| App Flutter | ✅ OK | Interface moderne |
| Graphique | ✅ OK | Historique en temps réel |
| Mode sombre | ✅ OK | Thème switchable |

### 4.2 Performance

**Temps de réponse:**
- Lecture capteurs: 100ms
- Réponse API: ~50ms
- Auto-refresh app: 2 secondes

**Précision:**
- Capteur MQ-2: Bonne sensibilité
- ADC ESP32: 12 bits (0-4095)

### 4.3 Démonstration
Le système a été testé avec plusieurs scénarios:1. **Cas normal:** Valeur gaz = 50-150, affichage vert2. **Cas danger:** Approche d'une source de gaz → valeur > 300, affichage rouge
3. **Contrôle vanne:** Buttons Open/Close fonctionnels

---

## 5. ANALYSISCRITIQUE

### 5.1 Points forts
- Architecture simple et efficace
- Code bien commenté
- Interface Flutter moderne
- Communication HTTP fiable
- Faible coût des composants

### 5.2 Limites identifiées
- Pas de chiffrement des communications
- Pas d'authentification
- Réseau local uniquement
- Dépendance au WiFi

### 5.3 Améliorations possibles
- Ajout de notifications push
- Ajout de base de données cloud
- Intégration avec assistants vocaux
- Ajout de plusieurs capteurs
- Sistema d'alerte par SMS

---

## 6. CONCLUSION

Ce projet a atteint ses objectifs. Le système de détection de gaz IoT fonctionne correctement. Il combine:

- **Hardware:** ESP32, MQ-2, servomoteur
- **Software:** Serveur HTTP, application Flutter
- **Communication:** WiFi, HTTP/JSON

L'implémentation est simple, fonctionnelle et modifiable. Elle peut servir de base pour des projets IoT plus complexes.

Le système est prêt pour une utilisation éducative ou prototype. Pour une utilisation professionnelle, des améliorations de sécurité seraient necessárias.

---

## 7. RÉFÉRENCES

- Documentation ESP32: https://www.espressif.com/
- Flutter: https://flutter.dev/
- Capteur MQ-2: Datasheet standard
- Servomoteur SG90: Documentation standard

---

**Rapport rédigé en français**
**Date: 2024**
**Version: 1.0**

---

*Fin du rapport*
