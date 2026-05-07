# GUIDE DE TESTS
## Système de Détection de Gaz IoT

---

## 1. TESTS À RÉALISER

### 1.1 Test Connexion Réseau
**Objectif:** Vérifier que l'ESP32 est connecté au WiFi

**Étapes:**
1. Ouvrir le moniteur série Arduino IDE
2. Baud rate: 115200
3. Vérifier l'affichage:
   - "=== SYSTÈME DE DÉTECTION DE GAZ ==="
   - "✓ WiFi connecté!"
   - "Adresse IP: 192.168.x.x"

**Résultat attendu:** IP affichée

---

### 1.2 Test Lecture Capteur (Cas Normal)
**Objectif:** Vérifier la lecture du capteur en l'absence de gaz

**Étapes:**
1. Ouvrir un navigateur web
2. Aller à: http://192.168.1.100/data
3. Vérifier la réponse JSON

**Résultat attendu:**
```json
{"gasValue": < 300,"gasStatus":"NORMAL","threshold":300}
```

**Valeur normale:** 0-100 (sans gaz nearby)

---

### 1.3 Test Détection danger
**Objectif:** Vérifier la détection quand il y a du gaz

**Étapes:**
1. Approcher une source de gaz (briquet, etc.)
2. Aller à http://192.168.1.100/data
3. Observer l'augmentation de la valeur

**Résultat attendu:**
- gasValue: ≥ 300
- gasStatus: "DANGER"

**ATTENTION:** Faire ce test dans un endroit ventilé!

---

### 1.4 Test Contrôle Système
**Objectif:** Tester l'allumage/arrêt du système

**Étapes:**
1. Allumer: http://192.168.1.100/system?state=on
2. Réponse: "System: ON"
3. Éteindre: http://192.168.1.100/system?state=off
4. Réponse: "System: OFF"

**Résultat:** Réponses correctes

---

### 1.5 Test Servomoteur (Vanne)
**Objectif:** Tester l'ouverture/fermeture de la vanne

**Étapes:**
1. Ouvrir vanne: http://192.168.1.100/servo?action=open
2. Observer rotation servomoteur (90°)
3. Fermer vanne: http://192.168.1.100/servo?action=close
4. Observer rotation (0°)

**Résultat:** Servomoteur tourne

---

### 1.6 Test Application Flutter
**Objectif:** Vérifier le fonctionnement de l'app

**Étapes:**
1. Installer l'app sur appareil Android
2. Vérifier connexion réseau (même WiFi)
3. Lancer l'app
4. Vérifier affichage valeur gaz
5. Tester boutons ON/OFF
6. Tester boutons Open/Close

**Résultat:** Interface fonctionnelle

---

## 2. TABLEAU DE BORD DES TESTS

| Test | Statut | Résultat |
|------|-------|----------|
| Connexion WiFi | ☐ | |
| Lecture Normale | ☐ | |
| Détection danger | ☐ | |
| System ON/OFF | ☐ | |
| Servo Open/Close | ☐ | |
| App Flutter | ☐ | |

---

## 3. DÉPANNAGE

### Problème 1: ESP32 ne se connecte pas au WiFi
**Solutions:**
- Vérifier SSID et mot de passe
- Vérifier distance routeur
- Redémarrer ESP32

### Problème 2: Application ne se connecte pas
**Solutions:**
- Vérifier IP correcte dans le code
- Vérifier même réseau WiFi
- Vérifier pare-feu

### Problème 3: Valeur gaz toujours 0
**Solutions:**
- Vérifier câblage du capteurs
- Vérifier broche ADC correcte
- Tester avec multimètre

### Problème 4: Servomoteur ne bouge pas
**Solutions:**
- Vérifier alimentation 5V
- Vérifier connexion GPIO
- Vérifier signal PWM

---

## 4. ADRESSES DE TEST

| Route | URL | Résultat |
|-------|-----|----------|
| /data | http://192.168.1.100/data | JSON valeur gaz |
| /system | http://192.168.1.100/system?state=on | System: ON |
| /servo | http://192.168.1.100/servo?action=open | Vanne: OUVERTE |

---

## 5. NOTES DE SÉCURITÉ

⚠️ **ATTENTION:**
- Ne pas exposer le capteurs aux gaz toxique longtemps
- Tester dans un endroit ventilé
- Débrancher l'ESP32 après utilisation
- Ne pas alimenter le servomoteur en continu

⚡ **Sécurité électrique:**
- Vérifier tensions avant branchement
- Ne pas dépasser 5V pour le servomoteur
- Utiliser une alimentation stable
