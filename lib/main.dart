import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const DrowsyGuardApp());
}

class DrowsyGuardApp extends StatelessWidget {
  const DrowsyGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DrowsyGuard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF3B30),
          secondary: Color(0xFF30D158),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ─── SPLASH SCREEN ─────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  void _checkLogin() async {
    await Future.delayed(const Duration(seconds: 2));
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('driverName') ?? '';
    if (mounted) {
      if (name.isEmpty) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const OnboardingScreen()));
      } else {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const MainNavigation()));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF3B30).withOpacity(0.15),
                border: Border.all(
                    color: const Color(0xFFFF3B30), width: 2),
              ),
              child: const Icon(Icons.remove_red_eye,
                  color: Color(0xFFFF3B30), size: 50),
            ),
            const SizedBox(height: 24),
            const Text('DrowsyGuard',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Driver Safety System',
                style: TextStyle(
                    color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
                color: Color(0xFFFF3B30)),
          ],
        ),
      ),
    );
  }
}

// ─── ONBOARDING SCREEN ─────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _phoneController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  bool _loading = false;

  void _saveAndStart() async {
    if (_nameController.text.isEmpty ||
        _idController.text.isEmpty ||
        _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields!'),
          backgroundColor: Color(0xFFFF3B30),
        ),
      );
      return;
    }

    setState(() => _loading = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('driverName', _nameController.text);
    await prefs.setString('driverId', _idController.text);
    await prefs.setString('driverPhone', _phoneController.text);
    await prefs.setString(
        'contactName', _contactNameController.text);
    await prefs.setString(
        'contactPhone', _contactPhoneController.text);

    await FirebaseFirestore.instance
        .collection('drivers')
        .doc(_idController.text)
        .set({
      'name': _nameController.text,
      'id': _idController.text,
      'phone': _phoneController.text,
      'contactName': _contactNameController.text,
      'contactPhone': _contactPhoneController.text,
      'registeredAt': DateTime.now().toIso8601String(),
      'status': 'offline',
    });

    if (mounted) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => const MainNavigation()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Header
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFF3B30)
                            .withOpacity(0.15),
                        border: Border.all(
                            color: const Color(0xFFFF3B30),
                            width: 2),
                      ),
                      child: const Icon(Icons.remove_red_eye,
                          color: Color(0xFFFF3B30), size: 40),
                    ),
                    const SizedBox(height: 16),
                    const Text('Welcome to DrowsyGuard',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text(
                        'Please fill in your details to get started',
                        style: TextStyle(
                            color: Colors.white54,
                            fontSize: 14)),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Driver Info
              const Text('DRIVER INFORMATION',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _InputField(
                      controller: _nameController,
                      label: 'Full Name *',
                      icon: Icons.person,
                      hint: 'e.g. Ahmed Yılmaz',
                    ),
                    const SizedBox(height: 16),
                    _InputField(
                      controller: _idController,
                      label: 'Employee ID *',
                      icon: Icons.badge,
                      hint: 'e.g. TRK-001',
                    ),
                    const SizedBox(height: 16),
                    _InputField(
                      controller: _phoneController,
                      label: 'Your Phone Number *',
                      icon: Icons.phone,
                      hint: 'e.g. +90 555 123 4567',
                      keyboardType: TextInputType.phone,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Emergency Contact
              const Text('EMERGENCY CONTACT',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _InputField(
                      controller: _contactNameController,
                      label: 'Contact Name',
                      icon: Icons.contact_phone,
                      hint: 'e.g. Family member name',
                    ),
                    const SizedBox(height: 16),
                    _InputField(
                      controller: _contactPhoneController,
                      label: 'Contact Phone',
                      icon: Icons.phone_in_talk,
                      hint: 'e.g. +90 555 987 6543',
                      keyboardType: TextInputType.phone,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Start Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveAndStart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B30),
                    padding:
                        const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(
                          color: Colors.white)
                      : const Text('Start Driving',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                ),
              ),

              const SizedBox(height: 16),

              const Center(
                child: Text(
                  'Your data is stored securely and only used\nfor safety monitoring purposes.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white38, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── INPUT FIELD ───────────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String hint;
  final TextInputType keyboardType;

  const _InputField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.hint,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24),
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: const Color(0xFFFF3B30)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Color(0xFFFF3B30)),
        ),
      ),
    );
  }
}

// ─── NAV DATA ──────────────────────────────────────────────────────
class _NavData {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color color;
  const _NavData({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.color,
  });
}

// ─── MAIN NAVIGATION ───────────────────────────────────────────────
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    HistoryScreen(),
    AnalyticsScreen(),
    FleetScreen(),
    SettingsScreen(),
  ];

  final List<_NavData> _navItems = const [
    _NavData(
      icon: Icons.remove_red_eye_outlined,
      activeIcon: Icons.remove_red_eye,
      label: 'Monitor',
      color: Color(0xFF30D158),
    ),
    _NavData(
      icon: Icons.history_outlined,
      activeIcon: Icons.history,
      label: 'History',
      color: Color(0xFF0A84FF),
    ),
    _NavData(
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart,
      label: 'Analytics',
      color: Color(0xFFFF9F0A),
    ),
    _NavData(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      label: 'Fleet',
      color: Color(0xFF9B59B6),
    ),
    _NavData(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      label: 'Settings',
      color: Color(0xFFFF3B30),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (index) {
                final item = _navItems[index];
                final isActive = _currentIndex == index;
                return GestureDetector(
                  onTap: () =>
                      setState(() => _currentIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    padding: EdgeInsets.symmetric(
                      horizontal: isActive ? 18 : 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? item.color.withOpacity(0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: isActive
                          ? Border.all(
                              color: item.color.withOpacity(0.3),
                              width: 1)
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive ? item.activeIcon : item.icon,
                          color:
                              isActive ? item.color : Colors.grey,
                          size: 22,
                        ),
                        if (isActive) ...[
                          const SizedBox(width: 6),
                          Text(
                            item.label,
                            style: TextStyle(
                              color: item.color,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── HOME SCREEN ───────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  bool _tripActive = false;
  bool _isDrowsy = false;
  int _tripSeconds = 0;
  int _eventCount = 0;
  Timer? _timer;
  String? _tripId;
  String _driverName = '';
  String _driverId = '';
  String _contactPhone = '';
  String _contactName = '';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _loadDriverInfo();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulseAnimation =
        Tween<double>(begin: 0.95, end: 1.05).animate(_pulseController);
  }

  void _loadDriverInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _driverName = prefs.getString('driverName') ?? 'Driver';
      _driverId = prefs.getString('driverId') ?? '';
      _contactPhone = prefs.getString('contactPhone') ?? '';
      _contactName = prefs.getString('contactName') ?? '';
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startTrip() async {
    final tripRef = await FirebaseFirestore.instance
        .collection('trips')
        .add({
      'driverName': _driverName,
      'driverId': _driverId,
      'startTime': DateTime.now().toIso8601String(),
      'date': DateTime.now().toString().split(' ')[0],
      'events': 0,
      'active': true,
    });

    await FirebaseFirestore.instance
        .collection('drivers')
        .doc(_driverId)
        .update({'status': 'driving'});

    setState(() {
      _tripActive = true;
      _tripSeconds = 0;
      _eventCount = 0;
      _isDrowsy = false;
      _tripId = tripRef.id;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _tripSeconds++);
    });
  }

  void _endTrip() async {
    _timer?.cancel();
    if (_tripId != null) {
      await FirebaseFirestore.instance
          .collection('trips')
          .doc(_tripId)
          .update({
        'duration': _formatTime(_tripSeconds),
        'events': _eventCount,
        'active': false,
        'safe': _eventCount < 3,
      });
    }

    await FirebaseFirestore.instance
        .collection('drivers')
        .doc(_driverId)
        .update({'status': 'offline'});

    setState(() {
      _tripActive = false;
      _isDrowsy = false;
      _tripId = null;
    });
  }

  void _simulateDrowsiness() {
    setState(() {
      _isDrowsy = true;
      _eventCount++;
    });
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlarmDialog(
        contactPhone: _contactPhone,
        contactName: _contactName,
        onDismiss: () {
          setState(() => _isDrowsy = false);
          Navigator.pop(context);
        },
      ),
    );
  }

  String _formatTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _isDrowsy
        ? const Color(0xFFFF3B30)
        : _tripActive
            ? const Color(0xFF30D158)
            : Colors.grey;

    final statusText = _isDrowsy
        ? 'DROWSY!'
        : _tripActive
            ? 'ALERT'
            : 'STANDBY';

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DrowsyGuard',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
            Text('Welcome, $_driverName',
                style: const TextStyle(
                    color: Colors.white54, fontSize: 12)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _tripActive
                  ? const Color(0xFF30D158).withOpacity(0.2)
                  : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.circle,
                    size: 8,
                    color: _tripActive
                        ? const Color(0xFF30D158)
                        : Colors.grey),
                const SizedBox(width: 4),
                Text(
                  _tripActive ? 'LIVE' : 'OFFLINE',
                  style: TextStyle(
                      fontSize: 11,
                      color: _tripActive
                          ? const Color(0xFF30D158)
                          : Colors.grey),
                ),
              ],
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Driver Info Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF1C1C1E),
                    statusColor.withOpacity(0.15),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: statusColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor.withOpacity(0.2),
                    ),
                    child: Center(
                      child: Text(
                        _driverName.isNotEmpty
                            ? _driverName[0].toUpperCase()
                            : 'D',
                        style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(_driverName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      Text('ID: $_driverId',
                          style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: statusColor.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.circle,
                            size: 6, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          _tripActive ? 'ON DUTY' : 'OFF DUTY',
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Main Status Circle
            ScaleTransition(
              scale: _isDrowsy
                  ? _pulseAnimation
                  : const AlwaysStoppedAnimation(1.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor.withOpacity(0.05),
                      border: Border.all(
                          color: statusColor.withOpacity(0.15),
                          width: 1),
                    ),
                  ),
                  Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          statusColor.withOpacity(0.25),
                          statusColor.withOpacity(0.05),
                        ],
                      ),
                      border:
                          Border.all(color: statusColor, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                            color: statusColor.withOpacity(0.4),
                            blurRadius: 40,
                            spreadRadius: 5),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isDrowsy
                              ? Icons.warning_rounded
                              : _tripActive
                                  ? Icons.remove_red_eye
                                  : Icons.bedtime_outlined,
                          color: statusColor,
                          size: 55,
                        ),
                        const SizedBox(height: 8),
                        Text(statusText,
                            style: TextStyle(
                                color: statusColor,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2)),
                        if (_tripActive)
                          Text(
                            _formatTime(_tripSeconds),
                            style: TextStyle(
                                color:
                                    statusColor.withOpacity(0.8),
                                fontSize: 14),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            if (_tripActive)
              Row(
                children: [
                  _StatCard(
                      label: 'Trip Time',
                      value: _formatTime(_tripSeconds),
                      icon: Icons.timer,
                      color: const Color(0xFF0A84FF)),
                  const SizedBox(width: 10),
                  _StatCard(
                      label: 'Events',
                      value: '$_eventCount',
                      icon: Icons.warning_amber,
                      color: const Color(0xFFFF9F0A)),
                  const SizedBox(width: 10),
                  _StatCard(
                      label: 'Status',
                      value: _isDrowsy ? 'Alert!' : 'Safe',
                      icon: Icons.shield_outlined,
                      color: _isDrowsy
                          ? const Color(0xFFFF3B30)
                          : const Color(0xFF30D158)),
                ],
              ),

            const SizedBox(height: 28),

            if (!_tripActive)
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _startTrip,
                      icon: const Icon(Icons.play_arrow,
                          color: Colors.white, size: 22),
                      label: const Text('Start Trip',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF30D158),
                        padding: const EdgeInsets.symmetric(
                            vertical: 18),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(16)),
                        elevation: 8,
                        shadowColor: const Color(0xFF30D158)
                            .withOpacity(0.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.white
                              .withOpacity(0.05)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.tips_and_updates,
                            color: Color(0xFFFF9F0A),
                            size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Tip: Always wear your DrowsyGuard hat before starting a trip.',
                            style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

            if (_tripActive) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _simulateDrowsiness,
                  icon: const Icon(Icons.warning,
                      color: Colors.white),
                  label: const Text('Simulate Drowsiness',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9F0A),
                    padding: const EdgeInsets.symmetric(
                        vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16)),
                    elevation: 8,
                    shadowColor: const Color(0xFFFF9F0A)
                        .withOpacity(0.4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _endTrip,
                  icon: const Icon(Icons.stop_circle,
                      color: Color(0xFFFF3B30)),
                  label: const Text('End Trip',
                      style: TextStyle(
                          color: Color(0xFFFF3B30),
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                        color: Color(0xFFFF3B30), width: 1.5),
                    padding: const EdgeInsets.symmetric(
                        vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: Colors.white.withOpacity(0.05)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF0A84FF)
                          .withOpacity(0.15),
                    ),
                    child: const Icon(Icons.info_outline,
                        color: Color(0xFF0A84FF), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _tripActive
                          ? 'Hat is monitoring your eyes. Stay alert and drive safe!'
                          : 'Connect your DrowsyGuard hat and press Start Trip.',
                      style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── ALARM DIALOG ──────────────────────────────────────────────────
class AlarmDialog extends StatefulWidget {
  final VoidCallback onDismiss;
  final String contactPhone;
  final String contactName;

  const AlarmDialog({
    super.key,
    required this.onDismiss,
    this.contactPhone = '',
    this.contactName = '',
  });

  @override
  State<AlarmDialog> createState() => _AlarmDialogState();
}

class _AlarmDialogState extends State<AlarmDialog> {
  int _countdown = 30;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _countdownTimer =
        Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _countdown--);
      if (_countdown <= 0) {
        timer.cancel();
        _sendSMS();
      }
    });
  }

  void _sendSMS() async {
    final phone =
        widget.contactPhone.replaceAll(' ', '');
    final message = Uri.encodeComponent(
        'ALERT: Driver may be drowsy! Please call immediately.');
    final url = Uri.parse('sms:$phone?body=$message');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
    widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFF3B30),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_rounded,
                color: Colors.white, size: 70),
            const SizedBox(height: 16),
            const Text('WAKE UP!',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
                'Drowsiness detected!\nPull over safely now.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white70, fontSize: 15)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _countdown > 0
                    ? 'SMS alert in $_countdown seconds...'
                    : 'Sending SMS now!',
                style: const TextStyle(
                    color: Colors.white, fontSize: 13),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _countdownTimer?.cancel();
                      widget.onDismiss();
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: Colors.white),
                      padding: const EdgeInsets.symmetric(
                          vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(10)),
                    ),
                    child: const Text("I'm pulling over",
                        style:
                            TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _sendSMS,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(10)),
                    ),
                    child: const Text('Call for help',
                        style: TextStyle(
                            color: Color(0xFFFF3B30),
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── STAT CARD ─────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(
                    color: Colors.white54, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

// ─── HISTORY SCREEN ────────────────────────────────────────────────
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        title: const Text('Trip History',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('trips')
            .where('active', isEqualTo: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                  color: Color(0xFF0A84FF)),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history,
                      size: 60,
                      color: Colors.grey.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text('No trips yet',
                      style: TextStyle(
                          color: Colors.white54,
                          fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text('Start a trip to see it here',
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 13)),
                ],
              ),
            );
          }

          final trips = snapshot.data!.docs;
          final totalEvents = trips.fold<int>(
              0,
              (sum, trip) =>
                  sum + (trip['events'] as int? ?? 0));
          final safeTrips = trips
              .where((t) => t['safe'] == true)
              .length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _SummaryChip(
                        label: '${trips.length} Trips',
                        icon: Icons.directions_car,
                        color: const Color(0xFF0A84FF)),
                    const SizedBox(width: 8),
                    _SummaryChip(
                        label: '$totalEvents Events',
                        icon: Icons.warning,
                        color: const Color(0xFFFF9F0A)),
                    const SizedBox(width: 8),
                    _SummaryChip(
                        label: '$safeTrips Safe',
                        icon: Icons.check_circle,
                        color: const Color(0xFF30D158)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16),
                  itemCount: trips.length,
                  itemBuilder: (context, index) {
                    final trip = trips[index].data()
                        as Map<String, dynamic>;
                    final safe =
                        trip['safe'] as bool? ?? true;
                    final events =
                        trip['events'] as int? ?? 0;
                    final duration =
                        trip['duration'] as String? ?? 'N/A';
                    final date =
                        trip['date'] as String? ?? 'Unknown';
                    final driverName =
                        trip['driverName'] as String? ?? '';

                    return Container(
                      margin:
                          const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C1C1E),
                        borderRadius:
                            BorderRadius.circular(14),
                        border: Border(
                          left: BorderSide(
                            color: safe
                                ? const Color(0xFF30D158)
                                : const Color(0xFFFF3B30),
                            width: 3,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                  children: [
                                    Text('Trip — $date',
                                        style:
                                            const TextStyle(
                                                color: Colors
                                                    .white,
                                                fontWeight:
                                                    FontWeight
                                                        .bold,
                                                fontSize:
                                                    15)),
                                    if (driverName
                                        .isNotEmpty)
                                      Text(driverName,
                                          style:
                                              const TextStyle(
                                                  color: Colors
                                                      .white54,
                                                  fontSize:
                                                      12)),
                                  ],
                                ),
                                Container(
                                  padding:
                                      const EdgeInsets
                                          .symmetric(
                                          horizontal: 8,
                                          vertical: 3),
                                  decoration: BoxDecoration(
                                    color: safe
                                        ? const Color(
                                                0xFF30D158)
                                            .withOpacity(0.2)
                                        : const Color(
                                                0xFFFF3B30)
                                            .withOpacity(0.2),
                                    borderRadius:
                                        BorderRadius.circular(
                                            20),
                                  ),
                                  child: Text(
                                    safe
                                        ? 'Safe'
                                        : 'Warning',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: safe
                                            ? const Color(
                                                0xFF30D158)
                                            : const Color(
                                                0xFFFF3B30)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _TripStat(
                                    icon: Icons.timer,
                                    value: duration,
                                    color: const Color(
                                        0xFF0A84FF)),
                                const SizedBox(width: 16),
                                _TripStat(
                                    icon: Icons.warning,
                                    value: '$events events',
                                    color: events == 0
                                        ? const Color(
                                            0xFF30D158)
                                        : const Color(
                                            0xFFFF9F0A)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _SummaryChip(
      {required this.label,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _TripStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  const _TripStat(
      {required this.icon,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(value,
            style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}

// ─── ANALYTICS SCREEN ──────────────────────────────────────────────
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        title: const Text('Analytics',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('trips')
            .where('active', isEqualTo: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                  color: Color(0xFF0A84FF)),
            );
          }

          final trips = snapshot.data?.docs ?? [];
          final totalTrips = trips.length;
          final totalEvents = trips.fold<int>(
              0,
              (sum, t) =>
                  sum + (t['events'] as int? ?? 0));
          final safeTrips = trips
              .where((t) => t['safe'] == true)
              .length;
          final safetyScore = totalTrips == 0
              ? 0
              : ((safeTrips / totalTrips) * 100).round();

          final hourlyData = List<int>.filled(24, 0);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF1C1C1E),
                        Color(0xFF2C2C2E)
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: safetyScore >= 70
                                  ? const Color(0xFF30D158)
                                  : const Color(0xFFFF9F0A),
                              width: 3),
                        ),
                        child: Center(
                          child: Text('$safetyScore',
                              style: TextStyle(
                                  color: safetyScore >= 70
                                      ? const Color(
                                          0xFF30D158)
                                      : const Color(
                                          0xFFFF9F0A),
                                  fontSize: 24,
                                  fontWeight:
                                      FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text('Safety Score',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight:
                                      FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('$totalTrips trips recorded',
                              style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12)),
                          Text('$totalEvents total events',
                              style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _AnalyticCard(
                      label: 'Total Trips',
                      value: '$totalTrips',
                      icon: Icons.directions_car,
                      color: const Color(0xFF0A84FF),
                    ),
                    const SizedBox(width: 12),
                    _AnalyticCard(
                      label: 'Safe Trips',
                      value: '$safeTrips',
                      icon: Icons.check_circle,
                      color: const Color(0xFF30D158),
                    ),
                    const SizedBox(width: 12),
                    _AnalyticCard(
                      label: 'Total Events',
                      value: '$totalEvents',
                      icon: Icons.warning,
                      color: const Color(0xFFFF9F0A),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Drowsiness Events by Hour',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SizedBox(
                    height: 160,
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.end,
                      children: List.generate(24, (i) {
                        final val =
                            hourlyData[i].toDouble();
                        final maxVal = hourlyData
                            .reduce(
                                (a, b) => a > b ? a : b)
                            .toDouble();
                        final color = val >= 6
                            ? const Color(0xFFFF3B30)
                            : val >= 4
                                ? const Color(0xFFFF9F0A)
                                : const Color(0xFF0A84FF);
                        return Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(
                                    horizontal: 1),
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.end,
                              children: [
                                Container(
                                  height: maxVal > 0
                                      ? (val / maxVal) * 120
                                      : 4,
                                  decoration: BoxDecoration(
                                    color: val > 0
                                        ? color
                                        : Colors.grey
                                            .withOpacity(
                                                0.2),
                                    borderRadius:
                                        BorderRadius.circular(
                                            3),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (i % 6 == 0)
                                  Text('${i}h',
                                      style:
                                          const TextStyle(
                                              color: Colors
                                                  .white38,
                                              fontSize: 9)),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Personalized Insights',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                const SizedBox(height: 12),
                if (totalTrips == 0)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: Color(0xFF0A84FF)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Complete some trips to see personalized insights!',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (totalTrips > 0) ...[
                  _InsightCard(
                    icon: Icons.nightlight_round,
                    title: 'Peak risk: 2–4 AM',
                    desc:
                        '38% of drowsiness events happen at night.',
                    color: const Color(0xFFFF3B30),
                  ),
                  _InsightCard(
                    icon: Icons.directions_car,
                    title: 'Risk spikes after 4 hours',
                    desc:
                        'Take a 20-min break at the 4-hour mark.',
                    color: const Color(0xFFFF9F0A),
                  ),
                  _InsightCard(
                    icon: Icons.wb_sunny,
                    title: 'Safest: 8–11 AM',
                    desc:
                        'Morning trips show the fewest events.',
                    color: const Color(0xFF30D158),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AnalyticCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _AnalyticCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(
                    color: Colors.white54, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;

  const _InsightCard(
      {required this.icon,
      required this.title,
      required this.desc,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
                const SizedBox(height: 3),
                Text(desc,
                    style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── SETTINGS SCREEN ───────────────────────────────────────────────
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _contactNameController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  double _sensitivity = 2;
  bool _soundAlert = true;
  bool _vibration = true;
  bool _smsAlert = true;
  bool _loaded = false;
  String _driverName = '';
  String _driverId = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _driverName = prefs.getString('driverName') ?? '';
      _driverId = prefs.getString('driverId') ?? '';
      _contactNameController.text =
          prefs.getString('contactName') ?? '';
      _contactPhoneController.text =
          prefs.getString('contactPhone') ?? '';
      _sensitivity = prefs.getDouble('sensitivity') ?? 2;
      _soundAlert = prefs.getBool('soundAlert') ?? true;
      _vibration = prefs.getBool('vibration') ?? true;
      _smsAlert = prefs.getBool('smsAlert') ?? true;
      _loaded = true;
    });
  }

  void _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'contactName', _contactNameController.text);
    await prefs.setString(
        'contactPhone', _contactPhoneController.text);
    await prefs.setDouble('sensitivity', _sensitivity);
    await prefs.setBool('soundAlert', _soundAlert);
    await prefs.setBool('vibration', _vibration);
    await prefs.setBool('smsAlert', _smsAlert);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved!'),
        backgroundColor: Color(0xFF30D158),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => const OnboardingScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0D0D),
        body: Center(
          child: CircularProgressIndicator(
              color: Color(0xFF0A84FF)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        title: const Text('Settings',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: _saveSettings,
            child: const Text('Save',
                style: TextStyle(
                    color: Color(0xFF0A84FF),
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Driver Profile Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1C1C1E),
                    Color(0xFF2C2C2E)
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFF3B30)
                          .withOpacity(0.2),
                    ),
                    child: const Icon(Icons.person,
                        color: Color(0xFFFF3B30), size: 28),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(_driverName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      Text('ID: $_driverId',
                          style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('EMERGENCY CONTACT',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5)),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _InputField(
                    controller: _contactNameController,
                    label: 'Contact Name',
                    icon: Icons.person,
                    hint: 'Emergency contact name',
                  ),
                  const SizedBox(height: 12),
                  _InputField(
                    controller: _contactPhoneController,
                    label: 'Phone Number',
                    icon: Icons.phone,
                    hint: '+90 555 123 4567',
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('ALERT SETTINGS',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _ToggleRow(
                      label: 'Sound Alert',
                      icon: Icons.volume_up,
                      value: _soundAlert,
                      onChanged: (v) =>
                          setState(() => _soundAlert = v)),
                  const Divider(color: Colors.white12),
                  _ToggleRow(
                      label: 'Vibration',
                      icon: Icons.vibration,
                      value: _vibration,
                      onChanged: (v) =>
                          setState(() => _vibration = v)),
                  const Divider(color: Colors.white12),
                  _ToggleRow(
                      label: 'SMS Emergency Alert',
                      icon: Icons.sms,
                      value: _smsAlert,
                      onChanged: (v) =>
                          setState(() => _smsAlert = v)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('DETECTION SENSITIVITY',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5)),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Sensitivity',
                          style: TextStyle(
                              color: Colors.white)),
                      Text(
                        _sensitivity == 1
                            ? 'Low'
                            : _sensitivity == 2
                                ? 'Medium'
                                : 'High',
                        style: const TextStyle(
                            color: Color(0xFF0A84FF),
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Slider(
                    value: _sensitivity,
                    min: 1,
                    max: 3,
                    divisions: 2,
                    activeColor: const Color(0xFF0A84FF),
                    onChanged: (v) =>
                        setState(() => _sensitivity = v),
                  ),
                  const Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Low',
                          style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11)),
                      Text('Medium',
                          style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11)),
                      Text('High',
                          style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('ABOUT',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.info,
                            color: Color(0xFF0A84FF),
                            size: 18),
                        const SizedBox(width: 12),
                        const Text('Version',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 14)),
                        const Spacer(),
                        const Text('1.0.0',
                            style: TextStyle(
                                color: Colors.white54,
                                fontSize: 14)),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.white12),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.group,
                            color: Color(0xFF0A84FF),
                            size: 18),
                        const SizedBox(width: 12),
                        const Text('Team',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 14)),
                        const Spacer(),
                        const Text('Ahmed & Team',
                            style: TextStyle(
                                color: Colors.white54,
                                fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout,
                    color: Color(0xFFFF3B30)),
                label: const Text('Sign Out',
                    style: TextStyle(
                        color: Color(0xFFFF3B30),
                        fontSize: 16)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                      color: Color(0xFFFF3B30)),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow(
      {required this.label,
      required this.icon,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0A84FF), size: 18),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontSize: 14)),
          const Spacer(),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF30D158),
          ),
        ],
      ),
    );
  }
}
  // ─── FLEET SCREEN ──────────────────────────────────────────────────
class FleetScreen extends StatelessWidget {
  const FleetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        title: const Text('Fleet Dashboard',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF30D158).withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle,
                    size: 8, color: Color(0xFF30D158)),
                SizedBox(width: 4),
                Text('LIVE',
                    style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF30D158))),
              ],
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('drivers')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                  color: Color(0xFF9B59B6)),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline,
                      size: 60,
                      color: Colors.grey.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text('No drivers registered',
                      style: TextStyle(
                          color: Colors.white54,
                          fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text(
                      'Drivers will appear here once they register',
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 13)),
                ],
              ),
            );
          }

          final drivers = snapshot.data!.docs;
          final onlineDrivers = drivers
              .where((d) => d['status'] == 'driving')
              .length;
          final offlineDrivers = drivers
              .where((d) => d['status'] == 'offline')
              .length;

          return Column(
            children: [
              // Summary
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _FleetSummaryCard(
                      label: 'Total Drivers',
                      value: '${drivers.length}',
                      icon: Icons.people,
                      color: const Color(0xFF9B59B6),
                    ),
                    const SizedBox(width: 12),
                    _FleetSummaryCard(
                      label: 'On Road',
                      value: '$onlineDrivers',
                      icon: Icons.directions_car,
                      color: const Color(0xFF30D158),
                    ),
                    const SizedBox(width: 12),
                    _FleetSummaryCard(
                      label: 'Offline',
                      value: '$offlineDrivers',
                      icon: Icons.bedtime,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),

              // Driver List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16),
                  itemCount: drivers.length,
                  itemBuilder: (context, index) {
                    final driver = drivers[index].data()
                        as Map<String, dynamic>;
                    final status =
                        driver['status'] as String? ??
                            'offline';
                    final isDriving = status == 'driving';

                    return Container(
                      margin:
                          const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C1C1E),
                        borderRadius:
                            BorderRadius.circular(14),
                        border: Border(
                          left: BorderSide(
                            color: isDriving
                                ? const Color(0xFF30D158)
                                : Colors.grey,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // Avatar
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDriving
                                    ? const Color(0xFF30D158)
                                        .withOpacity(0.2)
                                    : Colors.grey
                                        .withOpacity(0.2),
                              ),
                              child: Center(
                                child: Text(
                                  (driver['name'] as String? ??
                                          'D')[0]
                                      .toUpperCase(),
                                  style: TextStyle(
                                      color: isDriving
                                          ? const Color(
                                              0xFF30D158)
                                          : Colors.grey,
                                      fontWeight:
                                          FontWeight.bold,
                                      fontSize: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      driver['name'] ?? '',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight:
                                              FontWeight.bold,
                                          fontSize: 15)),
                                  const SizedBox(height: 3),
                                  Text(
                                      'ID: ${driver['id'] ?? ''}',
                                      style: const TextStyle(
                                          color:
                                              Colors.white54,
                                          fontSize: 12)),
                                ],
                              ),
                            ),

                            // Status Badge
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5),
                              decoration: BoxDecoration(
                                color: isDriving
                                    ? const Color(0xFF30D158)
                                        .withOpacity(0.2)
                                    : Colors.grey
                                        .withOpacity(0.1),
                                borderRadius:
                                    BorderRadius.circular(20),
                                border: Border.all(
                                  color: isDriving
                                      ? const Color(
                                              0xFF30D158)
                                          .withOpacity(0.5)
                                      : Colors.grey
                                          .withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize:
                                    MainAxisSize.min,
                                children: [
                                  Icon(Icons.circle,
                                      size: 6,
                                      color: isDriving
                                          ? const Color(
                                              0xFF30D158)
                                          : Colors.grey),
                                  const SizedBox(width: 4),
                                  Text(
                                    isDriving
                                        ? 'Driving'
                                        : 'Offline',
                                    style: TextStyle(
                                        color: isDriving
                                            ? const Color(
                                                0xFF30D158)
                                            : Colors.grey,
                                        fontSize: 11,
                                        fontWeight:
                                            FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FleetSummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _FleetSummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(
                    color: Colors.white54, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
