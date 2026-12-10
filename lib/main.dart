import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart' show kDebugMode, defaultTargetPlatform, TargetPlatform, kIsWeb;
import 'services/database_service.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/inventory_provider.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Initialize DatabaseService and, if running in debug, connect to the
  // local Realtime Database emulator. Use kIsWeb/defaultTargetPlatform so
  // we don't reference dart:io's Platform on web.
  await DatabaseService.instance.initDatabase();
  if (kDebugMode) {
    if (!kIsWeb) {
      try {
        final host = (defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : 'localhost');
        FirebaseDatabase.instance.useDatabaseEmulator(host, 9000);
        // ignore: avoid_print
        print('Connected to RTDB emulator at $host:9000');
      } catch (e) {
        // ignore: avoid_print
        print('Could not connect to RTDB emulator: $e');
      }
    } else {
      // ignore: avoid_print
      print('Skipping RTDB emulator connection on web (not supported in this build).');
    }
  }
  
  // Initialize notifications
  await NotificationService.instance.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          final lightTextTheme = GoogleFonts.interTextTheme();
          final darkTextTheme = GoogleFonts.interTextTheme(
            ThemeData.dark().textTheme,
          ).apply(
            bodyColor: Colors.white,
            displayColor: Colors.white,
          );

          return MaterialApp(
            title: 'Inventory Management',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: themeProvider.primaryColor,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
              textTheme: lightTextTheme,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: themeProvider.primaryColor,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
              textTheme: darkTextTheme,
              scaffoldBackgroundColor: const Color(0xFF121212),
              cardColor: const Color(0xFF1E1E1E),
            ),
            themeMode: themeProvider.isDarkMode 
                ? ThemeMode.dark 
                : ThemeMode.light,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}

