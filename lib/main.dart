import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';
import 'languages/app_localizations.dart';
import 'services/tts_service.dart';
import 'services/pdf_service.dart';
import 'services/auth_service.dart';
import 'services/ai_engine.dart';
import 'services/sensor_service.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/farm_profile_screen.dart';
import 'screens/education_screen.dart';
import 'screens/sensor_connection_screen.dart';

void main() async {
  // Capture all errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    print('FlutterError: ${details.exception}');
    print('StackTrace: ${details.stack}');
  };

  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Initialize database factory based on platform
    print('main: Detecting platform...');
    try {
      print('main: Initializing database...');
      await DatabaseHelper.instance.init();
      print('main: Database initialization complete');
    } catch (e, stackTrace) {
      print('main: Database initialization FAILED: $e');
      print('StackTrace: $stackTrace');
    }
    
    runApp(SoilAdvisorApp());
  }, (error, stackTrace) {
    print('Uncaught error: $error');
    print('StackTrace: $stackTrace');
  });
}

class SoilAdvisorApp extends StatefulWidget {
  @override
  _SoilAdvisorAppState createState() => _SoilAdvisorAppState();
}

class _SoilAdvisorAppState extends State<SoilAdvisorApp> {
  Locale _locale = Locale('en');

  void changeLanguage(String languageCode) {
    setState(() {
      _locale = Locale(languageCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Soil Fertility Advisor',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Color(0xFFF5F9F5),
        appBarTheme: AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Color(0xFF2E7D32),
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        ),
      ),
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('lg')],
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/home': (context) => MainScreen(locale: _locale, changeLanguage: changeLanguage),
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  final Locale locale;
  final Function(String) changeLanguage;

  MainScreen({required this.locale, required this.changeLanguage});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    final List<Widget> screens = [
      HomeScreen(locale: widget.locale),
      DashboardScreen(),
      HistoryScreen(),
      EducationScreen(locale: widget.locale),
      SettingsScreen(locale: widget.locale, changeLanguage: widget.changeLanguage),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco, color: Colors.lightGreen[200], size: 28),
            SizedBox(width: 8),
            Text(loc.get('app_title'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 8),
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('EN', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
                Switch(
                  value: widget.locale.languageCode == 'lg',
                  onChanged: (val) => widget.changeLanguage(val ? 'lg' : 'en'),
                  activeColor: Colors.amber,
                  inactiveThumbColor: Colors.white,
                ),
                Text('LG', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: Color(0xFF2E7D32),
        unselectedItemColor: Colors.grey[500],
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.science), label: loc.get('test_soil')),
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: loc.get('dashboard')),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: loc.get('history')),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learn'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: loc.get('settings')),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final Locale locale;
  HomeScreen({required this.locale});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double moisture = 50;
  double ph = 6.5;
  String soilType = 'Loamy';
  double farmSize = 1.0;
  double? nitrogen;
  double? phosphorus;
  double? potassium;

  String status = '';
  String cropRecommendation = '';
  String fertilizerRecommendation = '';
  String yieldEstimate = '';
  String riskWarning = '';
  String statusEmoji = '';
  Color statusColor = Colors.grey;
  bool showResult = false;
  bool isAnalyzing = false;
  bool isManualMode = true;
  int? currentFarmId;

  @override
  void initState() {
    super.initState();
    _loadActiveFarm();
    _listenToSensorData();
  }

  Future<void> _loadActiveFarm() async {
    try {
      print('HomeScreen: Loading active farm...');
      final farmerId = await AuthService.getCurrentFarmerId();
      print('HomeScreen: Current farmer ID: $farmerId');
      
      if (farmerId != null) {
        final farm = await DatabaseHelper.instance.getActiveFarm(farmerId);
        print('HomeScreen: Active farm found: ${farm != null}');
        
        if (farm != null) {
          setState(() {
            currentFarmId = farm['id'];
            farmSize = farm['farm_size'];
            soilType = farm['soil_type'] ?? 'Loamy';
          });
          print('HomeScreen: Farm loaded - ID: $currentFarmId, Size: $farmSize, Type: $soilType');
        } else {
          print('HomeScreen: No active farm found for farmer $farmerId');
        }
      } else {
        print('HomeScreen: No farmer ID found in session');
      }
    } catch (e) {
      print('HomeScreen._loadActiveFarm error: $e');
    }
  }

  void _listenToSensorData() {
    SensorService.sensorDataStream.listen((data) {
      if (!isManualMode && mounted) {
        setState(() {
          moisture = data['moisture'] ?? moisture;
          ph = data['ph'] ?? ph;
          nitrogen = data['nitrogen'];
          phosphorus = data['phosphorus'];
          potassium = data['potassium'];
        });
      }
    });
  }

  void analyzeSoil() {
    setState(() {
      isAnalyzing = true;
      showResult = false;
    });

    Future.delayed(Duration(milliseconds: 800), () {
      final result = AIEngine.analyzeSoil(
        moisture: moisture,
        ph: ph,
        soilType: soilType,
        farmSize: farmSize,
        nitrogen: nitrogen,
        phosphorus: phosphorus,
        potassium: potassium,
        language: widget.locale.languageCode,
      );

      setState(() {
        isAnalyzing = false;
        showResult = true;
        status = result['status'];
        statusEmoji = result['statusEmoji'];
        cropRecommendation = result['crop'];
        fertilizerRecommendation = result['fertilizer'];
        yieldEstimate = result['yieldEstimate'];
        riskWarning = result['riskWarning'];
        statusColor = _getStatusColor(result['yieldMultiplier']);
      });
    });
  }

  Color _getStatusColor(double multiplier) {
    if (multiplier >= 0.9) return Color(0xFF2E7D32);
    if (multiplier >= 0.75) return Color(0xFF1565C0);
    if (multiplier >= 0.6) return Color(0xFFEF6C00);
    return Color(0xFFE65100);
  }

  Future<void> saveResult() async {
    if (!showResult) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please analyze soil first')),
      );
      return;
    }

    if (currentFarmId == null) {
      print('HomeScreen.saveResult: No farm ID, prompting user to create farm');
      final shouldCreateFarm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('No Farm Profile'),
          content: Text('You need to create a farm profile first. Would you like to create one now?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2E7D32)),
              child: Text('CREATE FARM'),
            ),
          ],
        ),
      );

      if (shouldCreateFarm == true) {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FarmProfileScreen()),
        );
        await _loadActiveFarm();
        
        if (currentFarmId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Please create a farm to save results')),
          );
          return;
        }
      } else {
        return;
      }
    }

    try {
      print('HomeScreen.saveResult: Saving test for farm ID: $currentFarmId');
      await DatabaseHelper.instance.saveTest({
        'farm_id': currentFarmId,
        'date': DateFormat('dd/MM/yyyy – HH:mm').format(DateTime.now()),
        'moisture': moisture,
        'ph': ph,
        'nitrogen': nitrogen,
        'phosphorus': phosphorus,
        'potassium': potassium,
        'soil_type': soilType,
        'farm_size': farmSize,
        'crop': cropRecommendation,
        'fertilizer': fertilizerRecommendation,
        'yield_estimate': yieldEstimate,
        'status': status,
        'input_method': isManualMode ? 'manual' : 'sensor',
      });

      print('HomeScreen.saveResult: Test saved successfully');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved successfully!'),
          backgroundColor: Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('HomeScreen.saveResult error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save result'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(value: true, label: Text(loc.get('manual')), icon: Icon(Icons.touch_app, size: 18)),
                        ButtonSegment(value: false, label: Text(loc.get('sensor')), icon: Icon(Icons.sensors, size: 18)),
                      ],
                      selected: {isManualMode},
                      onSelectionChanged: (Set<bool> selection) {
                        setState(() => isManualMode = selection.first);
                      },
                    ),
                  ),
                  SizedBox(width: 12),
                  if (!isManualMode)
                    ElevatedButton.icon(
                      onPressed: () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => SensorConnectionScreen()));
                        setState(() {});
                      },
                      icon: Icon(SensorService.isConnected ? Icons.bluetooth_connected : Icons.bluetooth, size: 18),
                      label: Text(SensorService.isConnected ? 'Connected' : 'Connect', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SensorService.isConnected ? Colors.green : Colors.orange,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8),
          Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isManualMode && SensorService.isConnected)
                    Container(
                      padding: EdgeInsets.all(12),
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.sensors, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Text('Live sensor data', style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold, fontSize: 13)),
                          Spacer(),
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.green),
                          ),
                        ],
                      ),
                    ),
                  Text('${loc.get('moisture')}: ${moisture.toInt()}%',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: moisture, min: 0, max: 100, divisions: 100,
                    activeColor: Colors.blue,
                    onChanged: isManualMode ? (v) => setState(() => moisture = v) : null,
                  ),
                  Text('${loc.get('ph_level')}: ${ph.toStringAsFixed(1)}',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: ph, min: 0, max: 14, divisions: 56,
                    activeColor: Colors.orange,
                    onChanged: isManualMode ? (v) => setState(() => ph = v) : null,
                  ),
                  if (nitrogen != null || phosphorus != null || potassium != null) ...[
                    Divider(),
                    Text('NPK Levels', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey[600])),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _npkIndicator('N', nitrogen ?? 0, Colors.green),
                        _npkIndicator('P', phosphorus ?? 0, Colors.orange),
                        _npkIndicator('K', potassium ?? 0, Colors.blue),
                      ],
                    ),
                    SizedBox(height: 8),
                  ],
                  Text(loc.get('soil_type'), style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    value: soilType, isExpanded: true,
                    items: ['Loamy', 'Sandy', 'Clay', 'Sandy Loam']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setState(() => soilType = v!),
                  ),
                  SizedBox(height: 10),
                  Text('${loc.get('farm_size')}: ${farmSize.toStringAsFixed(1)} ${loc.get('acres')}',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: farmSize, min: 0.5, max: 10, divisions: 19,
                    activeColor: Colors.teal,
                    onChanged: (v) => setState(() => farmSize = v),
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: isAnalyzing ? null : analyzeSoil,
                      icon: isAnalyzing
                          ? SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Icon(Icons.analytics),
                      label: Text(isAnalyzing ? 'ANALYZING...' : loc.get('analyze'),
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 16),
          if (showResult)
            Card(
              color: statusColor.withOpacity(0.05),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: statusColor.withOpacity(0.3)),
                      ),
                      child: Text('$statusEmoji  $status',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: statusColor)),
                    ),
                    SizedBox(height: 20),
                    _resultRow(Icons.grass, loc.get('crop'), cropRecommendation, Colors.green[700]!),
                    Divider(),
                    _resultRow(Icons.inventory, loc.get('fertilizer'), fertilizerRecommendation, Colors.brown[700]!),
                    Divider(),
                    _resultRow(Icons.trending_up, loc.get('expected_yield'), yieldEstimate, Colors.orange[700]!),
                    if (riskWarning.isNotEmpty) ...[
                      Divider(),
                      Container(
                        padding: EdgeInsets.all(12),
                        margin: EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange[200]!),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber, color: Colors.orange[800], size: 20),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                riskWarning,
                                style: TextStyle(fontSize: 12, color: Colors.orange[900], height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: 20),
                    Wrap(
                      spacing: 10, runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        _actionBtn(Icons.save, loc.get('save'), Colors.blue, saveResult),
                        _actionBtn(Icons.description, loc.get('soil_passport'), Colors.brown, () {
                          Navigator.push(context, MaterialPageRoute(
                            builder: (_) => SoilPassportScreen(
                              moisture: moisture, ph: ph, soilType: soilType,
                              farmSize: farmSize, crop: cropRecommendation,
                              fertilizer: fertilizerRecommendation,
                              yieldEstimate: yieldEstimate, status: status,
                            ),
                          ));
                        }),
                        _actionBtn(Icons.school, 'Learn', Colors.purple, () {
                          Navigator.push(context, MaterialPageRoute(
                            builder: (_) => EducationScreen(locale: widget.locale),
                          ));
                        }),
                        _actionBtn(Icons.volume_up, 'Voice', Colors.orange, () {
                          String advice = TTSService.getAdvice(status, widget.locale.languageCode);
                          TTSService.speak(advice, language: widget.locale.languageCode);
                        }),
                        _actionBtn(Icons.picture_as_pdf, 'PDF', Colors.red, () {
                          PDFService.generateAndShareReport(
                            date: DateFormat('dd/MM/yyyy').format(DateTime.now()),
                            moisture: moisture, ph: ph, soilType: soilType,
                            farmSize: farmSize, crop: cropRecommendation,
                            fertilizer: fertilizerRecommendation,
                            yieldEstimate: yieldEstimate, status: status,
                            language: widget.locale.languageCode,
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _npkIndicator(String label, double value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey[600])),
        SizedBox(height: 4),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(
            value.toStringAsFixed(0),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color),
          ),
        ),
      ],
    );
  }

  Widget _resultRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: color)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label, style: TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color, foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      ),
    );
  }
}

class SoilPassportScreen extends StatelessWidget {
  final double moisture, ph, farmSize;
  final String soilType, crop, fertilizer, yieldEstimate, status;

  SoilPassportScreen({
    required this.moisture, required this.ph, required this.soilType,
    required this.farmSize, required this.crop, required this.fertilizer,
    required this.yieldEstimate, required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.get('soil_passport_card')), backgroundColor: Color(0xFF5D4037)),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFFFFF8E1), Color(0xFFFFF3CD)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Color(0xFF8D6E63), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.agriculture, size: 50, color: Color(0xFF5D4037)),
              SizedBox(height: 8),
              Text(loc.get('soil_passport_card'),
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF3E2723))),
              Text(loc.get('farm_location'), style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              SizedBox(height: 20),
              Divider(color: Color(0xFF8D6E63)),
              SizedBox(height: 16),
              _detail(loc.get('farm_size'), '${farmSize.toStringAsFixed(1)} ${loc.get('acres')}'),
              _detail(loc.get('soil_type'), soilType),
              _detail(loc.get('moisture'), '${moisture.toInt()}%'),
              _detail(loc.get('ph_level'), ph.toStringAsFixed(1)),
              _detail(loc.get('status'), status),
              Divider(color: Color(0xFF8D6E63)),
              _detail(loc.get('recommended_crop'), crop),
              _detail(loc.get('fertilizer_plan'), fertilizer),
              _detail(loc.get('expected_yield'), yieldEstimate),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF3E2723))),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(Icons.agriculture, color: Colors.white, size: 50),
                SizedBox(height: 10),
                Text(loc.get('farm_summary'),
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statBox(loc.get('status'), 'OPTIMAL', Colors.green[300]!),
                    _statBox(loc.get('crop'), 'MAIZE', Colors.blue[300]!),
                    _statBox(loc.get('expected_yield'), '35 bags', Colors.orange[300]!),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(loc.get('soil_health'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 16),
                  _healthBar(loc.get('moisture'), 0.65, Colors.blue),
                  _healthBar(loc.get('ph_level'), 0.70, Colors.orange),
                  _healthBar(loc.get('nutrients'), 0.55, Colors.green),
                  _healthBar(loc.get('organic_matter'), 0.60, Colors.brown),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String title, String value, Color color) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: Colors.white70, fontSize: 11)),
        SizedBox(height: 4),
        Text(value, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _healthBar(String label, double value, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ${(value * 100).toInt()}%', style: TextStyle(fontSize: 13)),
          SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> tests = [];

  @override
  void initState() {
    super.initState();
    loadTests();
  }

  Future<void> loadTests() async {
    final data = await DatabaseHelper.instance.getAllTests();
    setState(() => tests = data);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    if (tests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey[300]),
            SizedBox(height: 16),
            Text(loc.get('no_tests'), style: TextStyle(fontSize: 18, color: Colors.grey[400])),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: tests.length,
      itemBuilder: (context, index) {
        final test = tests[index];
        return Card(
          margin: EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: Color(0xFF2E7D32).withOpacity(0.1),
              child: Icon(Icons.science, color: Color(0xFF2E7D32)),
            ),
            title: Text('${test['date']}', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${test['crop']} | ${test['moisture'].toStringAsFixed(0)}%'),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                await DatabaseHelper.instance.deleteTest(test['id']);
                loadTests();
              },
            ),
          ),
        );
      },
    );
  }
}