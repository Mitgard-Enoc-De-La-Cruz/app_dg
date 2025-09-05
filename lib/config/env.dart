import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get baseUrl {
    //return dotenv.get('BASE_URL', fallback: 'http://192.168.1.2:3000');
    return dotenv.get('BASE_URL', fallback: 'http://192.168.1.4:3000');
  }

  static String get apiUrl => baseUrl;
}