/*
=============================================================================
 SYSTÈME DE DÉTECTION DE GAZ IoT - CODE ESP32
=============================================================================
 
 AUTEUR: Système IoT Complet
 DATE: 2024
 VERSION: 1.0
 
 COMPOSANTS:
 - ESP32 DevKit V1
 - Capteur MQ-2 (Gaz)
 - Servomoteur SG90 (Vanne)
 
 ROUTES API:
 - GET /data  → Retourne la valeur du gaz
 - GET /system?state=on|off → Active/Désactive le système
 - GET /servo?action=open|close → Ouvre/Ferme la vanne
 
=============================================================================
*/

// ============================================================================
// LIBRAIRIES
// ============================================================================

#include <WiFi.h>
#include <WebServer.h>
#include <ServoESP32.h>
#include <analogWrite.h>

// ============================================================================
// CONFIGURATION - MODIFIER ICI
// ============================================================================

// === WiFi ===
const char* ssid = "VOTRE_WIFI_SSID";          // Nom du WiFi
const char* password = "VOTRE_MOT_DE_PASSE"; // Mot de passe WiFi

// === BROCHES ESP32 ===
const int GAZ_SENSOR_PIN = 34;      // broche ADC pour MQ-2
const int SERVO_PIN = 13;          // broche pour servomoteur

// === SEUILS ===
const int DANGER_THRESHOLD = 300; // Seuil de danger (0-4095)

// ============================================================================
// VARIABLES GLOBALES
// ============================================================================

Servo myServo;  // Objet servomoteur

bool systemState = false;  // État du système (ON/OFF)
bool servoState = false;    // État vanne (false = fermée, true = ouverte)

int gasValue = 0;          // Valeur brute du gaz
String gasStatus = "NORMAL"; // Statut (NORMAL/DANGER)

// ============================================================================
// FONCTION: CONFIGURATION INITIALE
// ============================================================================

void setup() {
  Serial.begin(115200);  // initialisation port série
  Serial.println("\n=== SYSTÈME DE DÉTECTION DE GAZ ===");
  
  // Configuration des broches
  pinMode(GAZ_SENSOR_PIN, INPUT);  // Capteur gaz en entrée
  pinMode(SERVO_PIN, OUTPUT);     // Servomoteur en sortie
  
  // Initialisation servomoteur
  myServo.attach(SERVO_PIN);
  myServo.write(0);  // Position fermée au départ
  delay(500);
  
  // Connexion WiFi
  connectWiFi();
  
  // Démarrage du serveur HTTP
  startServer();
  
  Serial.println("\n=== CONFIGURATION TERMINÉE ===");
}

// ============================================================================
// BOUCLE PRINCIPALE
// ============================================================================

void loop() {
  // Le serveur HTTP gère les requêtes automatiquement
  delay(10);
  
  // Lecture du capteurs toutes les 100ms
  static unsigned long lastRead = 0;
  if (millis() - lastRead > 100) {
    readGasSensor();
    lastRead = millis();
  }
}

// ============================================================================
// FONCTION: CONNEXION WI-FI
// ============================================================================

void connectWiFi() {
  Serial.println("\n[1] Connexion au WiFi...");
  Serial.print("    SSID: ");
  Serial.println(ssid);
  
  WiFi.begin(ssid, password);
  
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 20) {
    delay(500);
    Serial.print(".");
    attempts++;
  }
  
  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("\n    ✓ WiFi connecté!");
    Serial.print("    Adresse IP: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("\n    ✗ Échec connexion WiFi!");
  }
}

// ============================================================================
// FONCTION: DÉMARRAGE SERVEUR HTTP
// ============================================================================

void startServer() {
  Serial.println("\n[2] Démarrage serveur HTTP...");
  
  // Déclaration des routes API
  server.on("/", handleRoot);
  server.on("/data", handleData);
  server.on("/system", handleSystem);
  server.on("/servo", handleServo);
  server.on("/status", handleStatus);
  
  // Démarrage serveur
  server.begin();
  Serial.println("    ✓ Serveur HTTP actif!");
  Serial.print("    URL: http://");
  Serial.println(WiFi.localIP());
}

// ============================================================================
// FONCTION: LECTURE CAPTEUR GAZ
// ============================================================================

void readGasSensor() {
  // Lecture analogique du capteurs MQ-2
  gasValue = analogRead(GAZ_SENSOR_PIN);
  
  // Détermination du statut
  if (gasValue >= DANGER_THRESHOLD) {
    gasStatus = "DANGER";
  } else {
    gasStatus = "NORMAL";
  }
  
  // Debug
  Serial.print("[CAPTEUR] Gaz: ");
  Serial.print(gasValue);
  Serial.print(" | Statut: ");
  Serial.println(gasStatus);
}

// ============================================================================
// HANDLERS HTTP - RACINE
// ============================================================================

void handleRoot() {
  String html = R"(
    <!DOCTYPE html>
    <html>
    <head>
      <title>Système Détection Gaz</title>
      <meta charset="UTF-8">
      <style>
        body { font-family: Arial; margin: 40px; background: #f0f0f0; }
        .card { background: white; padding: 20px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h1 { color: #2196F3; }
        .status { font-size: 24px; font-weight: bold; }
        .normal { color: green; }
        .danger { color: red; }
      </style>
    </head>
    <body>
      <div class="card">
        <h1>🏠 Système de Détection de Gaz</h1>
        <p><b>Statut:</b> <span class="status)S" + gasStatus + R"(">)S" + gasValue + R"(</span></p>
        <p><b>Valeur gaz:</b> )S" + String(gasValue) + R"(</p>
        <p><b>Mode:</b> )S" + String(systemState ? "ACTIF" : "INACTIF") + R"(</p>
        <p><b>Vanne:</b> )S" + String(servoState ? "OUVERTE" : "FERMÉE") + R"(</p>
        <hr>
        <p><a href="/data">📊 API /data</a></p>
        <p><a href="/system?state=on">▶ Allumer Système</a></p>
        <p><a href="/system?state=off">⏹ Éteindre Système</a></p>
        <p><a href="/servo?action=open">🔓 Ouvrir Vanne</a></p>
        <p><a href="/servo?action=close">🔒 Fermer Vanne</a></p>
      </div>
    </body>
    </html>
  )";
  
  // Replace placeholder
  html.replace(")S", gasStatus == "DANGER" ? "danger" : "normal");
  
  server.send(200, "text/html", html);
}

// ============================================================================
// HANDLER: /data - VALEUR DU GAZ
// ============================================================================

void handleData() {
  // Créer JSON avec les données
  String json = "{";
  json += "\"gasValue\":" + String(gasValue) + ",";
  json += "\"gasStatus\":\"" + gasStatus + "\",";
  json += "\"threshold\":" + String(DANGER_THRESHOLD);
  json += "}";
  
  server.send(200, "application/json", json);
  Serial.println("[API] /datacalled");
}

// ============================================================================
// HANDLER: /system - MARCHE/ARRÊT
// ============================================================================

void handleSystem() {
  // Vérifier paramètre state
  if (server.hasArg("state")) {
    String state = server.arg("state");
    
    if (state == "on") {
      systemState = true;
      server.send(200, "text/plain", "System: ON");
      Serial.println("[SYSTÈME] Allumé");
    } else if (state == "off") {
      systemState = false;
      server.send(200, "text/plain", "System: OFF");
      Serial.println("[SYSTÈME] Éteint");
    } else {
      server.send(400, "text/plain", "Invalid state! Use: on or off");
    }
  } else {
    // Retourner état actuel
    server.send(200, "text/plain", systemState ? "System: ON" : "System: OFF");
  }
}

// ============================================================================
// HANDLER: /servo - CONTRÔLE VANNE
// ============================================================================

void handleServo() {
  // Vérifier paramètre action
  if (server.hasArg("action")) {
    String action = server.arg("action");
    
    if (action == "open") {
      // Ouvrir la vanne (rotation 90°)
      myServo.write(90);
      servoState = true;
      delay(500);
      server.send(200, "text/plain", "Vanne: OUVERTE");
      Serial.println("[VANNE] Ouverte");
      
    } else if (action == "close") {
      // Fermer la vanne (rotation 0°)
      myServo.write(0);
      servoState = false;
      delay(500);
      server.send(200, "text/plain", "Vanne: FERMÉE");
      Serial.println("[VANNE] Fermée");
      
    } else {
      server.send(400, "text/plain", "Invalid action! Use: open or close");
    }
  } else {
    // Retourner état actuel
    server.send(200, "text/plain", servoState ? "Vanne: OUVERTE" : "Vanne: FERMÉE");
  }
}

// ============================================================================
// HANDLER: /status - ÉTAT COMPLET
// ============================================================================

void handleStatus() {
  // Créer JSON complet
  String json = "{";
  json += "\"system\":" + String(systemState ? "true" : "false") + ",";
  json += "\"servo\":" + String(servoState ? "true" : "false") + ",";
  json += "\"gasValue\":" + String(gasValue) + ",";
  json += "\"gasStatus\":\"" + gasStatus + "\",";
  json += "\"threshold\":" + String(DANGER_THRESHOLD);
  json += "}";
  
  server.send(200, "application/json", json);
  Serial.println("[API] /status called");
}

// ============================================================================
// Objet server global
// ============================================================================

WebServer server(80);
