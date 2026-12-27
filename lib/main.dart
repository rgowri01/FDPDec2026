import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'widgets/profile_photo_widget.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FacultyFdpApp());
}

class FacultyFdpApp extends StatelessWidget {
  const FacultyFdpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Faculty FDP Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF6A1B9A),
        scaffoldBackgroundColor: const Color(0xFFF5F5FF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF6A1B9A),
          foregroundColor: Colors.white,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ------------------------------------------------
// 1. SPLASH SCREEN
// ------------------------------------------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginAndNavigate();
  }

  Future<void> _checkLoginAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            isLoggedIn ? const DashboardScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF6A1B9A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school, size: 90, color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Faculty FDP\nManagement',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 30),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------
// 2. LOGIN SCREEN
// ------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _userKey = 'saved_username';
  static const _passKey = 'saved_password';

  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final enteredUser = _userController.text.trim();
    final enteredPass = _passController.text;

    if (enteredUser.isEmpty || enteredPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter both username and password.')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString(_userKey);
    final savedPass = prefs.getString(_passKey);

    if (savedUser == null || savedPass == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No account found. Tap Create Account first.')),
      );
      return;
    }

    if (enteredUser != savedUser || enteredPass != savedPass) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid username or password.')),
      );
      return;
    }

    await prefs.setBool('is_logged_in', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const DashboardScreen()),
    );
  }

  Future<void> _showCreateAccountDialog() async {
    final newUserController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Account'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: newUserController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: newPassController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password (min 6 chars)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmPassController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm Password',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A1B9A),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final u = newUserController.text.trim();
                final p = newPassController.text;
                final c = confirmPassController.text;

                if (u.length < 3) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Username must be at least 3 characters.')),
                  );
                  return;
                }
                if (p.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Password must be at least 6 characters.')),
                  );
                  return;
                }
                if (p != c) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Passwords do not match.')),
                  );
                  return;
                }

                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(_userKey, u);
                await prefs.setString(_passKey, p);
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (created == true && mounted) {
      _userController.text = newUserController.text.trim();
      _passController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Account created. Enter your password to log in.')),
      );
    }

    newUserController.dispose();
    newPassController.dispose();
    confirmPassController.dispose();
  }

  void _showForgotPasswordDialog() {
    final resetController = TextEditingController(text: _userController.text);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Forgot Password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter your username or college email to receive a reset link.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: resetController,
                decoration: const InputDecoration(
                  labelText: 'Username or Email',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A1B9A),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final value = resetController.text.trim();
                Navigator.pop(dialogContext);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      value.isEmpty
                          ? 'Please enter a username or email first.'
                          : 'Password reset instructions sent to $value.',
                    ),
                  ),
                );
              },
              child: const Text('Send Link'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFF6A1B9A),
                child: Icon(Icons.person, size: 45, color: Colors.white),
              ),
              const SizedBox(height: 16),
              const Text(
                'Faculty FDP Management',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _userController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A1B9A),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _login,
                  child: const Text('Login', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _showCreateAccountDialog,
                child: const Text(
                  'Create Account',
                  style: TextStyle(
                    color: Color(0xFF6A1B9A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: _showForgotPasswordDialog,
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    color: Color(0xFF6A1B9A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------
// 3. HOME DASHBOARD
// ------------------------------------------------
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<Map<String, String>> facultyList = [
    {'name': 'Dr. Anitha K', 'dept': 'CSE', 'email': 'anitha@college.edu'},
    {'name': 'Mr. Manoj R', 'dept': 'ECE', 'email': 'manoj@college.edu'},
    {'name': 'Dr. Priya S', 'dept': 'IT', 'email': 'priya@college.edu'},
  ];

  // Set to 0 if you want strictly the in-memory list count; 22 + 3 = 25 on first load.
  final int baseFacultyCount = 22;
  final int totalFdps = 3;

  Future<void> _openFacultyManagement() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FacultyListScreen(facultyList: facultyList),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showNotificationsSheet() {
    const notifications = [
      'FDP session reminder: Project Development at 10:00 AM.',
      'New faculty records can be added from Faculty Management.',
      'Remote faculty API data is ready to refresh.',
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6A1B9A),
                  ),
                ),
                const SizedBox(height: 10),
                ...notifications.map(
                  (msg) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.notifications_active_outlined,
                      color: Color(0xFF6A1B9A),
                    ),
                    title: Text(msg),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF6A1B9A);
    const bannerPurple = Color(0xFF7B2CBF);
    const cardBorder = Color(0xFFD5C5E8);

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: primaryPurple),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Faculty FDP\nManagement',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('FDP Schedule'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ScheduleScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.group),
              title: const Text('Faculty Management'),
              onTap: () async {
                Navigator.pop(context);
                await _openFacultyManagement();
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud_outlined),
              title: const Text('Remote Data'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RemoteFacultyScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: _logout,
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'FDP Dashboard',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications, size: 26),
            onPressed: _showNotificationsSheet,
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.5, 0.85),
                radius: 1.5,
                colors: [
                  Color(0xFFE7DDF5),
                  Color(0xFFF6F2FC),
                  Color(0xFFEDE4FA),
                ],
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
            child: Column(
              children: [
                // Top Banner Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [bannerPurple, primaryPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: primaryPurple.withValues(alpha: 0.22),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        color: Colors.white,
                        size: 54,
                      ),
                      SizedBox(width: 18),
                      Expanded(
                        child: Text(
                          'Faculty Development\nProgramme',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            height: 1.22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2x2 Navigation Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.03,
                  children: [
                    _DashboardTileCard(
                      icon: Icons.calendar_month_rounded,
                      iconColor: const Color(0xFF8E24AA),
                      label: 'FDP Schedule',
                      borderColor: cardBorder,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ScheduleScreen(),
                          ),
                        );
                      },
                    ),
                    _DashboardTileCard(
                      icon: Icons.groups_rounded,
                      iconColor: const Color(0xFF5E35B1),
                      label: 'Faculty\nManagement',
                      borderColor: cardBorder,
                      onTap: _openFacultyManagement,
                    ),
                    _DashboardTileCard(
                      icon: Icons.cloud_queue_rounded,
                      iconColor: const Color(0xFF1565C0),
                      label: 'Remote Data',
                      borderColor: cardBorder,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RemoteFacultyScreen(),
                          ),
                        );
                      },
                    ),
                    _DashboardTileCard(
                      icon: Icons.settings_rounded,
                      iconColor: primaryPurple,
                      label: 'Settings',
                      borderColor: cardBorder,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Bottom Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.groups_rounded,
                        iconColor: primaryPurple,
                        label: 'Total Faculty',
                        value: '${baseFacultyCount + facultyList.length}',
                        borderColor: cardBorder,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.layers_rounded,
                        iconColor: const Color(0xFF3949AB),
                        label: 'FDPs',
                        value: '$totalFdps',
                        borderColor: cardBorder,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardTileCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color borderColor;
  final VoidCallback onTap;

  const _DashboardTileCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A1B9A).withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 58, color: iconColor),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF141414),
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color borderColor;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A1B9A).withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 40, color: iconColor),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF222222),
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111111),
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------
// 4. FDP SCHEDULE SCREEN
// ------------------------------------------------
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  static const List<Map<String, String>> sessions = [
    {
      'date': 'Dec 21',
      'title': 'Inauguration & Introduction',
      'time': '10:00 AM - 11:00 AM',
    },
    {
      'date': 'Dec 22',
      'title': 'Visual studio & Hands-on Training',
      'time': '10:30 AM - 03:30 PM',
    },
    {
      'date': 'Dec 23',
      'title': 'Flutter Basics and Hands-on Training',
      'time': '10:30 AM - 03:30 PM',
    },
    {
      'date': 'Dec 24',
      'title': 'Frameworks - Flutter+Dart',
      'time': '10:00 AM - 03:30 PM',
    },
    {
      'date': 'Dec 26',
      'title': 'Android Studio basic and hands-on Training',
      'time': '10:00 AM - 03:30 PM',
    },
    {
      'date': 'Dec 27',
      'title': 'project Development',
      'time': '10:00 AM - 03:30 PM',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FDP Schedule')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: sessions.length,
        itemBuilder: (context, index) {
          final item = sessions[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFE1BEE7),
                child: Text(
                  item['date']!.split(' ')[1],
                  style: const TextStyle(
                    color: Color(0xFF6A1B9A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                item['title']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${item['date']} • ${item['time']}'),
            ),
          );
        },
      ),
    );
  }
}

// ------------------------------------------------
// 5. FACULTY LIST & ADD SCREEN
// ------------------------------------------------
class FacultyListScreen extends StatefulWidget {
  final List<Map<String, dynamic>> facultyList;
  const FacultyListScreen({super.key, required this.facultyList});

  @override
  State<FacultyListScreen> createState() => _FacultyListScreenState();
}

class _FacultyListScreenState extends State<FacultyListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openRegisterFaculty() async {
    final newFaculty = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const RegisterFacultyScreen()),
    );

    if (newFaculty != null && mounted) {
      setState(() {
        widget.facultyList.add(newFaculty);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${newFaculty['name']} added.')));
    }
  }

  Future<void> _openFacultyProfile(Map<String, dynamic> faculty) async {
    final result = await Navigator.push<FacultyProfileResult>(
      context,
      MaterialPageRoute(
        builder: (_) => FacultyProfileScreen(
          faculty: Map<String, String>.from(faculty),
        ),
      ),
    );

    if (result == null || !mounted) return;

    final idx = widget.facultyList.indexOf(faculty);
    if (idx == -1) return;

    if (result.action == ProfileActionType.deleted) {
      final deletedName = faculty['name'] ?? 'Faculty';
      setState(() {
        widget.facultyList.removeAt(idx);
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$deletedName removed.')));
    } else if (result.action == ProfileActionType.updated &&
        result.faculty != null) {
      setState(() {
        widget.facultyList[idx] = result.faculty!;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${result.faculty!['name']} updated.')),
      );
    }
  }

  List<Map<String, dynamic>> get _filteredFaculty {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return widget.facultyList;

    return widget.facultyList.where((faculty) {
      final name = (faculty['name'] ?? '').toLowerCase();
      final dept = (faculty['dept'] ?? '').toLowerCase();
      final email = (faculty['email'] ?? '').toLowerCase();
      return name.contains(q) || dept.contains(q) || email.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF6A1B9A);
    final items = _filteredFaculty;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F2FC),
      appBar: AppBar(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Faculty Management',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        onPressed: _openRegisterFaculty,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search Faculty',
                prefixIcon: const Icon(Icons.search, color: primaryPurple),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFD5C5E8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: primaryPurple,
                    width: 1.8,
                  ),
                ),
              ),
            ),
          ),

          // Faculty List
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      'No faculty found.',
                      style: TextStyle(color: Colors.black54, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 84),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final faculty = items[index];
                      final name = faculty['name'] ?? 'Unnamed';
                      final dept = faculty['dept'] ?? 'General';
                      final email = faculty['email'] ?? '';
                      final location = faculty['location'] ?? '';

                      final subtitleParts = <String>[
                        dept,
                        if (email.isNotEmpty) email,
                        if (location.isNotEmpty) location,
                      ];

                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: Color(0xFFD9C9EA)),
                        ),
                        child: ListTile(
                          onTap: () => _openFacultyProfile(faculty),
                          leading: CircleAvatar(
                            backgroundColor: primaryPurple,
                            child: Icon(
                              faculty['hasPhoto'] == 'yes'
                                  ? Icons.camera_alt
                                  : Icons.person,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(subtitleParts.join(' • ')),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                widget.facultyList.remove(faculty);
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------
// 6. REGISTER FACULTY SCREEN
// ------------------------------------------------
class RegisterFacultyScreen extends StatefulWidget {
  const RegisterFacultyScreen({super.key});

  @override
  State<RegisterFacultyScreen> createState() => _RegisterFacultyScreenState();
}

class _RegisterFacultyScreenState extends State<RegisterFacultyScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();

  String? _selectedDept;

  static const List<String> _departments = [
    'CSE',
    'ECE',
    'IT',
    'EEE',
    'ME',
    'Civil',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _fillSampleLocation() {
    setState(() => _locationController.text = 'Pollachi, TN');
  }

  void _saveFaculty() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter Full Name.')));
      return;
    }

    Navigator.pop(context, <String, String>{
      'name': name,
      'dept': _selectedDept ?? 'General',
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'location': _locationController.text.trim(),
      'hasPhoto': 'yes',
    });
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF7A7385), fontSize: 15),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Icon(prefixIcon, color: const Color(0xFF4A4458)),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFCBBCE0), width: 1.4),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF6A1B9A), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF6A1B9A);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F2FC),
      appBar: AppBar(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Register Faculty',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        child: Column(
          children: [
            const ProfilePhotoWidget(),
            const SizedBox(height: 20),

            // Full Name
            TextField(
              controller: _nameController,
              decoration: _fieldDecoration(
                hint: 'Full Name',
                prefixIcon: Icons.person_outline,
              ),
            ),
            const SizedBox(height: 12),

            // Department Dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedDept,
              items: _departments
                  .map(
                    (dept) => DropdownMenuItem(value: dept, child: Text(dept)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _selectedDept = value),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF2B2533),
              ),
              decoration: _fieldDecoration(
                hint: 'Department',
                prefixIcon: Icons.menu_book_outlined,
              ),
            ),
            const SizedBox(height: 12),

            // Email
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: _fieldDecoration(
                hint: 'Email',
                prefixIcon: Icons.mail_outline,
              ),
            ),
            const SizedBox(height: 12),

            // Mobile Number
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: _fieldDecoration(
                hint: 'Mobile Number',
                prefixIcon: Icons.phone_outlined,
              ),
            ),
            const SizedBox(height: 12),

            // Location (Optional)
            TextField(
              controller: _locationController,
              decoration: _fieldDecoration(
                hint: 'Location (Optional)',
                prefixIcon: Icons.location_on_outlined,
                suffixIcon: IconButton(
                  tooltip: 'Use sample location',
                  icon: const Icon(Icons.my_location, color: Color(0xFF3A3542)),
                  onPressed: _fillSampleLocation,
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _saveFaculty,
                child: const Text(
                  'Save',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------
// 7. FACULTY PROFILE SCREEN
// ------------------------------------------------
enum ProfileActionType { none, updated, deleted }

class FacultyProfileResult {
  final ProfileActionType action;
  final Map<String, String>? faculty;

  const FacultyProfileResult._(this.action, this.faculty);

  factory FacultyProfileResult.updated(Map<String, String> faculty) =>
      FacultyProfileResult._(ProfileActionType.updated, faculty);

  factory FacultyProfileResult.deleted() =>
      const FacultyProfileResult._(ProfileActionType.deleted, null);
}

class FacultyProfileScreen extends StatefulWidget {
  final Map<String, String> faculty;

  const FacultyProfileScreen({super.key, required this.faculty});

  @override
  State<FacultyProfileScreen> createState() => _FacultyProfileScreenState();
}

class _FacultyProfileScreenState extends State<FacultyProfileScreen> {
  late Map<String, String> _faculty;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _deptCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locationCtrl;

  bool _isEditing = false;
  bool _hasUpdated = false;

  @override
  void initState() {
    super.initState();
    _faculty = Map<String, String>.from(widget.faculty);
    _nameCtrl = TextEditingController(text: _faculty['name'] ?? '');
    _deptCtrl = TextEditingController(text: _faculty['dept'] ?? '');
    _emailCtrl = TextEditingController(text: _faculty['email'] ?? '');
    _phoneCtrl = TextEditingController(text: _faculty['phone'] ?? '');
    _locationCtrl = TextEditingController(text: _faculty['location'] ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _deptCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  void _startEditing() {
    _nameCtrl.text = _faculty['name'] ?? '';
    _deptCtrl.text = _faculty['dept'] ?? '';
    _emailCtrl.text = _faculty['email'] ?? '';
    _phoneCtrl.text = _faculty['phone'] ?? '';
    _locationCtrl.text = _faculty['location'] ?? '';
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    setState(() => _isEditing = false);
  }

  void _saveInlineEdit() {
    final updatedName = _nameCtrl.text.trim();
    setState(() {
      _faculty = {
        ..._faculty,
        'name':
            updatedName.isEmpty ? (_faculty['name'] ?? 'Unnamed') : updatedName,
        'dept': _deptCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'location': _locationCtrl.text.trim(),
      };
      _hasUpdated = true;
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Faculty profile saved.')),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Faculty'),
          content: Text('Remove ${_faculty['name'] ?? 'this faculty member'}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      Navigator.pop(context, FacultyProfileResult.deleted());
    }
  }

  InputDecoration _editDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Icon(icon, color: const Color(0xFF6A1B9A)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFD9C9EA), width: 1.4),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF6A1B9A), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF6A1B9A);
    const borderSoft = Color(0xFFD9C9EA);

    final name = _faculty['name'] ?? 'Dr. Anitha K';
    final dept = (_faculty['dept'] ?? 'CSE').trim();
    final deptLabel = dept.isEmpty
        ? 'Department'
        : (dept.endsWith('Department') ? dept : '$dept Department');
    final email =
        (_faculty['email'] ?? '').isEmpty ? 'Not provided' : _faculty['email']!;
    final phone = (_faculty['phone'] ?? '').isEmpty
        ? '+91 98765 43210'
        : _faculty['phone']!;
    final location = (_faculty['location'] ?? '').isEmpty
        ? 'Pollachi, TN'
        : _faculty['location']!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.pop(
          context,
          _hasUpdated ? FacultyProfileResult.updated(_faculty) : null,
        );
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F2FC),
        appBar: AppBar(
          backgroundColor: primaryPurple,
          foregroundColor: Colors.white,
          centerTitle: true,
          title: const Text(
            'Faculty Profile',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          actions: [
            if (_isEditing)
              TextButton(
                onPressed: _saveInlineEdit,
                child: const Text(
                  'Save',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              )
            else
              IconButton(
                tooltip: 'Edit Profile',
                icon: const Icon(Icons.edit),
                onPressed: _startEditing,
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
          child: Column(
            children: [
              const ProfilePhotoWidget(),
              const SizedBox(height: 18),
              if (_isEditing) ...[
                TextField(
                  controller: _nameCtrl,
                  decoration:
                      _editDecoration('Full Name', Icons.person_outline),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _deptCtrl,
                  decoration: _editDecoration(
                    'Department',
                    Icons.school_outlined,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _editDecoration('Email', Icons.mail_outline),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _editDecoration(
                    'Mobile Number',
                    Icons.phone_outlined,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _locationCtrl,
                  decoration: _editDecoration(
                    'Location',
                    Icons.location_on_outlined,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _saveInlineEdit,
                          icon: const Icon(Icons.check, size: 20),
                          label: const Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: primaryPurple,
                            side: const BorderSide(
                              color: primaryPurple,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _cancelEditing,
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF141414),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  deptLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF4A4458),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderSoft, width: 1.4),
                  ),
                  child: Column(
                    children: [
                      _ProfileInfoRow(icon: Icons.mail_outline, text: email),
                      const Divider(height: 1, color: Color(0xFFEDE4F7)),
                      _ProfileInfoRow(icon: Icons.phone_outlined, text: phone),
                      const Divider(height: 1, color: Color(0xFFEDE4F7)),
                      _ProfileInfoRow(
                        icon: Icons.location_on_outlined,
                        text: location,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _startEditing,
                          icon: const Icon(Icons.edit, size: 20),
                          label: const Text(
                            'Edit',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFFD32F2F),
                            side: const BorderSide(
                              color: Color(0xFFE57373),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _confirmDelete,
                          icon: const Icon(Icons.delete_outline, size: 22),
                          label: const Text(
                            'Delete',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ProfileInfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4A4458), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF1F1B24),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------
// 9. REMOTE FACULTY DATA (REST API)
// ------------------------------------------------
class RemoteFacultyScreen extends StatefulWidget {
  const RemoteFacultyScreen({super.key});

  @override
  State<RemoteFacultyScreen> createState() => _RemoteFacultyScreenState();
}

class _RemoteFacultyScreenState extends State<RemoteFacultyScreen> {
  late Future<List<dynamic>> _remoteFacultyFuture;

  @override
  void initState() {
    super.initState();
    _remoteFacultyFuture = _fetchRemoteFaculty();
  }

  Future<List<dynamic>> _fetchRemoteFaculty() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return const [
      {'name': 'Dr. Ravi M', 'institute': 'Anna University', 'role': 'male'},
      {'name': 'Dr. Sneha R', 'institute': 'IIT Madras', 'role': 'female'},
      {'name': 'Prof. Arun P', 'institute': 'NIT Trichy', 'role': 'male'},
    ];
  }

  void _refresh() {
    setState(() {
      _remoteFacultyFuture = _fetchRemoteFaculty();
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF6A1B9A);
    const borderSoft = Color(0xFFD9C9EA);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F2FC),
      appBar: AppBar(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Remote Faculty Data',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh API Data',
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _remoteFacultyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryPurple),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Failed to load remote faculty data.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryPurple,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _refresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final items = snapshot.data ?? const [];

          return RefreshIndicator(
            color: primaryPurple,
            onRefresh: () async {
              _refresh();
              await _remoteFacultyFuture;
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final person = items[index];
                final isFemale = person['role'] == 'female';

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderSoft, width: 1.4),
                    boxShadow: [
                      BoxShadow(
                        color: primaryPurple.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: const Color(0xFFD9C9EA),
                          child: Icon(
                            isFemale ? Icons.face_3 : Icons.face,
                            size: 36,
                            color: const Color(0xFF283593),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                person['name'] ?? '',
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF141414),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                person['institute'] ?? '',
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF4A4458),
                                  fontWeight: FontWeight.w500,
                                ),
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
          );
        },
      ),
    );
  }
}

// ------------------------------------------------
// 10. SETTINGS SCREEN
// ------------------------------------------------
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkTheme = false;
  bool _notifications = true;

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('About App'),
        content: const Text(
          'Faculty FDP Management App\nVersion 1.0.0\n\nManage FDP schedules, faculty profiles, and remote data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('is_logged_in', false);
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF6A1B9A);
    const borderSoft = Color(0xFFD9C9EA);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F2FC),
      appBar: AppBar(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
        children: [
          _SettingsCard(
            borderColor: borderSoft,
            child: ListTile(
              leading: const Icon(
                Icons.settings_outlined,
                color: primaryPurple,
                size: 28,
              ),
              title: const Text(
                'App Preferences',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('App Preferences opened.')),
                );
              },
            ),
          ),
          _SettingsCard(
            borderColor: borderSoft,
            child: SwitchListTile(
              secondary: const Icon(
                Icons.dark_mode_outlined,
                color: primaryPurple,
                size: 28,
              ),
              title: const Text(
                'Dark Theme',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              activeThumbColor: Colors.white,
              activeTrackColor: primaryPurple,
              value: _darkTheme,
              onChanged: (value) {
                setState(() => _darkTheme = value);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      value
                          ? 'Dark Theme toggled ON (wire to MaterialApp themeMode later).'
                          : 'Dark Theme toggled OFF.',
                    ),
                  ),
                );
              },
            ),
          ),
          _SettingsCard(
            borderColor: borderSoft,
            child: SwitchListTile(
              secondary: const Icon(
                Icons.notifications_none,
                color: primaryPurple,
                size: 28,
              ),
              title: const Text(
                'Notifications',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              activeThumbColor: Colors.white,
              activeTrackColor: primaryPurple,
              value: _notifications,
              onChanged: (value) {
                setState(() => _notifications = value);
              },
            ),
          ),
          _SettingsCard(
            borderColor: borderSoft,
            child: ListTile(
              leading: const Icon(
                Icons.info_outline,
                color: primaryPurple,
                size: 28,
              ),
              title: const Text(
                'About App',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showAboutDialog,
            ),
          ),
          _SettingsCard(
            borderColor: borderSoft,
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red, size: 28),
              title: const Text(
                'Logout',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
              onTap: _confirmLogout,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Color borderColor;
  final Widget child;

  const _SettingsCard({required this.borderColor, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.3),
      ),
      child: child,
    );
  }
}
