import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/student/student_home_screen.dart';
import 'screens/teacher/teacher_home_screen.dart';
import 'screens/admin/admin_panel_screen.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/timer_provider.dart';
import 'providers/cloudinary_provider.dart';
import 'providers/questions_provider.dart';
import 'providers/student_timer_provider.dart';
import 'theme_manager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'providers/rating_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Firebase'i başlat
    await Firebase.initializeApp();

    // Locale verilerini başlat
    await initializeDateFormatting('tr_TR');
    Intl.defaultLocale = 'tr_TR';

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => NavigationProvider()),
          ChangeNotifierProvider(create: (_) => TimerProvider()),
          ChangeNotifierProvider(create: (_) => CloudinaryProvider()),
          ChangeNotifierProvider(create: (_) => QuestionsProvider()),
          ChangeNotifierProvider(create: (_) => StudentTimerProvider()),
          ChangeNotifierProvider(create: (_) => RatingProvider()),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e) {
    print('Firebase başlatma hatası: $e');
    // Hata durumunda da uygulamayı başlat
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => NavigationProvider()),
          ChangeNotifierProvider(create: (_) => TimerProvider()),
          ChangeNotifierProvider(create: (_) => CloudinaryProvider()),
          ChangeNotifierProvider(create: (_) => QuestionsProvider()),
          ChangeNotifierProvider(create: (_) => StudentTimerProvider()),
          ChangeNotifierProvider(create: (_) => RatingProvider()),
        ],
        child: const MyApp(),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp(
      title: 'Pusula',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/student_home': (context) => const StudentHomeScreen(),
        '/teacher_home': (context) => TeacherHomeScreen() as Widget,
        '/admin_panel': (context) => const AdminPanelScreen(),
      },
    );
  }
}
