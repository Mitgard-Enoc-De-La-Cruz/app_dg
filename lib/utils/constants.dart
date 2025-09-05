import '../config/env.dart';

  class AppConstants {
    // API Endpoints
    static final String baseUrl = Env.baseUrl;
    static final String apiUrl = '$baseUrl';

    // Storage Keys
    static const String authTokenKey = 'auth_token';
    static const String userDataKey = 'user_data';
    static const String firstLaunchKey = 'first_launch';

    // App Constants
    static const String appName = 'Sistema de Asistencia QR';
    static const String appVersion = '1.0.0';

    // Timeouts
    static const int apiTimeout = 30000; // 30 seconds
    static const int qrValidityMinutes = 5;

    // Regex Patterns
    static final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
    );
    static final RegExp dniRegex = RegExp(r'^[0-9]{8}$');
    static final RegExp phoneRegex = RegExp(r'^[0-9]{9}$');
  }

  class AppRoutes {
    static const String login = '/login';
    static const String adminHome = '/admin/home';
    static const String employeeHome = '/employee/home';
    static const String userList = '/admin/users';
    static const String userDetail = '/admin/user-detail';
    static const String qrScanner = '/admin/qr-scanner';
    static const String manualAttendance = '/admin/manual-attendance';
    static const String generateQR = '/employee/generate-qr';
    static const String attendanceHistory = '/employee/attendance-history';
    static const String profile = '/profile';
    static const String settings = '/settings';
  }

  class AppMessages {
    static const String loginSuccess = 'Inicio de sesión exitoso';
    static const String loginError = 'Error en el inicio de sesión';
    static const String logoutSuccess = 'Sesión cerrada exitosamente';
    static const String qrGenerated = 'QR generado exitosamente';
    static const String qrError = 'Error al generar QR';
    static const String attendanceRegistered = 'Asistencia registrada exitosamente';
    static const String attendanceError = 'Error al registrar asistencia';
    static const String noInternet = 'No hay conexión a internet';
    static const String serverError = 'Error del servidor';
    static const String unauthorized = 'No autorizado';
    static const String forbidden = 'Permisos insuficientes';
  }