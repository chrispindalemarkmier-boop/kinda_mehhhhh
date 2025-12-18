import 'package:flutter/material.dart';
import 'package:prototype/Services/Database/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/client_home.dart';
import 'screens/admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize auth service (and database)
  final authService = AuthService();
  await authService.init();

  runApp(MyApp(authService: authService));
}

class MyApp extends StatelessWidget {
  final AuthService authService;

  const MyApp({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CBSUA Vehicle Registration',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => FutureBuilder(
              future: authService.getCurrentUserType(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  if (snapshot.data == 'admin') {
                    return AdminDashboard();
                  } else if (snapshot.data == 'client') {
                    return ClientHomeScreen();
                  } else {
                    return LoginScreen();
                  }
                }
                return Scaffold(
                    body: Center(child: CircularProgressIndicator()));
              },
            ),
        '/login': (context) => LoginScreen(),
        '/client-home': (context) => ClientHomeScreen(),
        '/admin-dashboard': (context) => AdminDashboard(),
      },
    );
  }
}
