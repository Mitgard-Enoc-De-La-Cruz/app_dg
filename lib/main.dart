import 'package:app/screens/admin/admin_home.dart';
import 'package:app/screens/employee/employee_home.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'config/env.dart';
import 'models/user_model.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/config_provider.dart';
import 'screens/auth/login_screen.dart';
import 'config/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  print('✅ BASE_URL: ${dotenv.get('BASE_URL')}');
  print('✅ Env.apiUrl: ${Env.apiUrl}');
  print('✅ Login URL: ${Env.apiUrl}/auth/login');

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => ConfigProvider()),
      ],
      child: MaterialApp(
        title: 'Sistema de Asistencia QR',
        theme: appTheme,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('es', 'ES'),
        ],
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            if (authProvider.isLoading) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // 🔹 Si está autenticado y el token sigue siendo válido → va al home
            if (authProvider.isAuthenticated) {
              return _buildHomeScreen(authProvider.user!);
            }

            // 🔹 Si no → va al login
            return LoginScreen();
          },
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }

  Widget _buildHomeScreen(User user) {
    if (user.nivelPermisos == 1) {
      return AdminHome();
    } else {
      return EmployeeHome();
    }
  }
}
