/*
=============================================================================
 SYSTÈME DE DÉTECTION DE GAZ IoT - APPLICATION FLUTTER
=============================================================================

 AUTEUR: Système IoT Complet
 DATE: 2024
 VERSION: 1.0

 FONCTIONNALITÉS:
 - Affichage valeur gaz en temps réel
 - Statut NORMAL/DANGER avec couleurs
 - Boutons ON/OFF système
 - Boutons OPEN/CLOSE servomoteur
 - Graphique historique du gaz
 - Mode sombre
 - Auto-refresh (2 secondes)
 - Gestion erreurs

=============================================================================
*/

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

// ============================================================================
// CONSTANTES
// ============================================================================

// === CONFIGURATION - MODIFIER ICI ===
const String ESP32_IP = "192.168.1.100";  // IP de l'ESP32
const String BASE_URL = "http://192.168.1.100";

// === API Routes ===
const String API_DATA = "/data";
const String API_SYSTEM = "/system";
const String API_SERVO = "/servo";

// === Seuils ===
const int DANGER_THRESHOLD = 300;

// === Intervalles ===
const Duration AUTO_REFRESH = Duration(seconds: 2);

// ============================================================================
// MODÈLE DE DONNÉES
// ============================================================================

class GasData {
  final int gasValue;
  final String gasStatus;
  final int threshold;

  GasData({
    required this.gasValue,
    required this.gasStatus,
    required this.threshold,
  });

  factory GasData.fromJson(Map<String, dynamic> json) {
    return GasData(
      gasValue: json['gasValue'] ?? 0,
      gasStatus: json['gasStatus'] ?? 'NORMAL',
      threshold: json['threshold'] ?? 300,
    );
  }

  bool get isDanger => gasValue >= threshold;
}

class SystemStatus {
  final bool systemOn;
  final bool servoOpen;
  final GasData gasData;

  SystemStatus({
    required this.systemOn,
    required this.servoOpen,
    required this.gasData,
  });

  factory SystemStatus.fromJson(Map<String, dynamic> json) {
    return SystemStatus(
      systemOn: json['system'] ?? false,
      servoOpen: json['servo'] ?? false,
      gasData: GasData.fromJson(json),
    );
  }
}

// ============================================================================
// APPLICATION PRINCIPALE
// ============================================================================

void main() {
  runApp(const GasDetectorApp());
}

class GasDetectorApp extends StatefulWidget {
  const GasDetectorApp({super.key});

  @override
  State<GasDetectorApp> createState() => _GasDetectorAppState();
}

class _GasDetectorAppState extends State<GasDetectorApp> {
  // Theme sombre ou clair
  bool _isDarkMode = true;

  // Données
  GasData? _gasData;
  bool _systemOn = false;
  bool _servoOpen = false;
  bool _isLoading = true;
  String _errorMessage = "";

  // Historique pour le graphique
  final List<int> _gasHistory = [];
  static const int MAX_HISTORY = 20;

  // Timer pour auto-refresh
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  // ============================================================================
  // FONCTIONS HTTP
  // ============================================================================

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(AUTO_REFRESH, (_) {
      _fetchData();
    });
  }

  Future<void> _fetchData() async {
    try {
      final response = await http.get(
        Uri.parse('$BASE_URL$API_DATA'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        setState(() {
          _gasData = GasData.fromJson(json);
          _isLoading = false;
          _errorMessage = "";

          // Ajouter à l'historique
          _gasHistory.add(_gasData!.gasValue);
          if (_gasHistory.length > MAX_HISTORY) {
            _gasHistory.removeAt(0);
          }
        });
      } else {
        _setError("Erreur serveur: ${response.statusCode}");
      }
    } catch (e) {
      _setError("Erreur connexion: $e");
    }
  }

  Future<void> _setSystemState(bool state) async {
    try {
      final response = await http.get(
        Uri.parse('$BASE_URL$API_SYSTEM?state=${state ? "on" : "off"}'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        setState(() {
          _systemOn = state;
        });
      }
    } catch (e) {
      _setError("Erreur: $e");
    }
  }

  Future<void> _setServoState(bool open) async {
    try {
      final response = await http.get(
        Uri.parse('$BASE_URL$API_SERVO?action=${open ? "open" : "close"}'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        setState(() {
          _servoOpen = open;
        });
      }
    } catch (e) {
      _setError("Erreur: $e");
    }
  }

  void _setError(String message) {
    setState(() {
      _errorMessage = message;
      _isLoading = false;
    });
  }

  void _toggleDarkMode() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  // ============================================================================
  // INTERFACE UTILISATEUR
  // ============================================================================

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Détection Gaz',
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? _darkTheme : _lightTheme,
      home: HomeScreen(
        gasData: _gasData,
        systemOn: _systemOn,
        servoOpen: _servoOpen,
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        gasHistory: _gasHistory,
        isDarkMode: _isDarkMode,
        onSystemToggle: _setSystemState,
        onServoToggle: _setServoState,
        onRefresh: _fetchData,
        onDarkModeToggle: _toggleDarkMode,
      ),
    );
  }

  // ============================================================================
  // THÈMES
  // ============================================================================

  ThemeData get _lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      );

  ThemeData get _darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      );
}

// ============================================================================
// ÉCRAN PRINCIPAL
// ============================================================================

class HomeScreen extends StatelessWidget {
  final GasData? gasData;
  final bool systemOn;
  final bool servoOpen;
  final bool isLoading;
  final String errorMessage;
  final List<int> gasHistory;
  final bool isDarkMode;
  final Function(bool) onSystemToggle;
  final Function(bool) onServoToggle;
  final VoidCallback onRefresh;
  final VoidCallback onDarkModeToggle;

  const HomeScreen({
    super.key,
    required this.gasData,
    required this.systemOn,
    required this.servoOpen,
    required this.isLoading,
    required this.errorMessage,
    required this.gasHistory,
    required this.isDarkMode,
    required this.onSystemToggle,
    required this.onServoToggle,
    required this.onRefresh,
    required this.onDarkModeToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🏠 Détection Gaz IoT'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: onDarkModeToggle,
            tooltip: isDarkMode ? 'Mode clair' : 'Mode sombre',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => onRefresh(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // === CARD: VALEUR DU GAZ ===
              _buildGasCard(context),

              const SizedBox(height: 16),

              // === CARD: CONTRÔLE SYSTÈME ===
              _buildSystemCard(context),

              const SizedBox(height: 16),

              // === CARD: CONTRÔLE SERVO ===
              _buildServoCard(context),

              const SizedBox(height: 16),

              // === CARD: GRAPHIQUE ===
              _buildChartCard(context),

              const SizedBox(height: 16),

              // === ERREUR ===
              if (errorMessage.isNotEmpty) _buildErrorCard(context),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================================
  // WIDGETS
  // ============================================================================

  Widget _buildGasCard(BuildContext context) {
    final isDanger = gasData?.isDanger ?? false;
    final color = isDanger ? Colors.red : Colors.green;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.local_gas_station,
              size: 48,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            Text(
              'Valeur du Gaz',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (isLoading)
              const CircularProgressIndicator()
            else
              Text(
                '${gasData?.gasValue ?? 0}',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                gasData?.gasStatus ?? 'NORMAL',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Seuil: $DANGER_THRESHOLD',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.power_settings, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Système',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: systemOn ? null : () => onSystemToggle(true),
                    icon: const Icon(Icons.power_on),
                    label: const Text('ON'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: systemOn ? () => onSystemToggle(false) : null,
                    icon: const Icon(Icons.power_off),
                    label: const Text('OFF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'État: ${systemOn ? "ACTIF" : "INACTIF"}',
                style: TextStyle(
                  color: systemOn ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServoCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.meeting_room, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'Vanne (Servomoteur)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: servoOpen ? null : () => onServoToggle(true),
                    icon: const Icon(Icons.lock_open),
                    label: const Text('OUVRIR'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: servoOpen ? () => onServoToggle(false) : null,
                    icon: const Icon(Icons.lock),
                    label: const Text('FERMER'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Vanne: ${servoOpen ? "OUVERTE" : "FERMÉE"}',
                style: TextStyle(
                  color: servoOpen ? Colors.orange : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.show_chart, color: Colors.purple),
                const SizedBox(width: 8),
                Text(
                  'Historique du Gaz',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: gasHistory.isEmpty
                  ? const Center(child: Text("Aucune donnée"))
                  : LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 100,
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: (gasHistory.length - 1).toDouble(),
                        minY: 0,
                        maxY: 500,
                        lineBarsData: [
                          LineChartBarData(
                            spots: gasHistory
                                .asMap()
                                .entries
                                .map(
                                  (e) => FlSpot(
                                    e.key.toDouble(),
                                    e.value.toDouble(),
                                  ),
                                )
                                .toList(),
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.blue.withOpacity(0.2),
                            ),
                          ),
                        ],
                        extraLinesData: ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: DANGER_THRESHOLD.toDouble(),
                              color: Colors.red,
                              strokeWidth: 2,
                              dashArray: [5, 5],
                              label: HorizontalLineLabel(
                                show: true,
                                labelResolver: (line) => 'Danger',
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context) {
    return Card(
      color: Colors.red.shade100,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
