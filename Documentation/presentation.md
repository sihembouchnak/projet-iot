# PRÉSENTATION POWERPOINT
## Système de Détection de Gaz IoT

---

## PLAN DE PRÉSENTATION

### Slide 1: Titre
# SYSTÈME DE DÉTECTION DE GAZ IoT
## Avec ESP32 et Flutter
**Projet IoT - 2024**

---

### Slide 2: Introduction
# CONTEXTE ET PROBLÉMATIQUE
- Les fuites de gaz sont dangereuses
- Besoin de détection automatique
- Surveillance à distance
- Contrôle de vanne nécessaire

---

### Slide 3: Objectifs
# OBJECTIFS DU PROJET
- Détecter les fuites de gaz en temps réel
- Contrôler une vanne à distance
- Interface mobile moderne
- Alertes en cas de danger

---

### Slide 4: Architecture
# ARCHITECTURE DU SYSTÈME
```
┌─────────┐    WiFi    ┌─────────────┐
│  ESP32  │◄──────────►│ Application │
│ Capteur │            │   Flutter   │
│ Servo   │            │             │
└─────────┘            └─────────────┘
```

---

### Slide 5: Composants
# COMPOSANTS UTILISÉS
- **ESP32:** Microcontrôleur WiFi
- **MQ-2:** Capteur de gaz
- **SG90:** Servomoteur
- **Flutter:** Application mobile

---

### Slide 6: Schéma
# SCHÉMA DE CONNEXION
```
MQ-2 ──(A0)── ESP32 ──(GPIO)── Servo
              │
              │ WiFi
              ▼
         Application
```

---

### Slide 7: Fonctionnement
# FONCTIONNEMENT
1. Lecture du capteurs en continu
2. Comparaison avec le seuil
3. Envoi vers l'application
4. Contrôle via boutons

---

### Slide 8: API
# ROUTES API
- **/data** → Valeur du gaz
- **/system** → ON/OFF
- **/servo** → Open/Close

---

### Slide 9: Interface
# INTERFACE FLUTTER
- Affichage valeur gaz
- Statut (Normal/Danger)
- Boutons contrôle
- Graphique historique

---

### Slide 10: Code ESP32
# CODE ESP32
- Connexion WiFi
- Serveur HTTP
- API routes
- Contrôle servomoteur

---

### Slide 11: Code Flutter
# CODE FLUTTER
- HTTP client
- Auto-refresh (2s)
- Gestion erreurs
- Mode sombre

---

### Slide 12: Tests
# RÉSULTATS DES TESTS
- ✓ Connexion WiFi
- ✓ Lecture capteurs
- ✓ Détection danger
- ✓ Contrôle servomoteur

---

### Slide 13: Démonstration
# DÉMONSTRATION
[Démonstration live du système]

---

### Slide 14: Améliorations
# AMÉLIORATIONS POSSIBLES
- Notifications push
- Base de données cloud
- Multiple capteurs
- Mode alpin

---

### Slide 15: Conclusion
# CONCLUSION
- Système fonctionnel
- Détection temps réel
- Interface moderne
- Contrôle à distance

---

### Slide 16: Questions
# QUESTIONS
## Merci pour votre attention!

---

## RÉGLES DE PRÉSENTATION

###-format
- Titres courts
- Phrases courtes
- Maximum 5-6 points par slide
- Icônes pour illustrer
- Codes couleurs

### Temps
- 15-20 minutes total
- 1-2 minutes par slide
- Questions à la fin

### Conseils
- Utiliser des images
- Montrer le code
- Démontrer en live
- Être concis

---

*Fin de la présentation*
