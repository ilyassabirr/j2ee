import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        title: 'PFA Mobile',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0F172A), // --bg-primary
          primaryColor: const Color(0xFF3B82F6), // --accent-primary
          cardColor: const Color(0xFF1E293B), // --bg-secondary
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF3B82F6), // --accent-primary
            secondary: Color(0xFF10B981), // --accent-secondary
            surface: Color(0xFF1E293B), // --bg-secondary
            // background property is deprecated, using surface instead or just omitting if redundant with default
            onPrimary: Colors.white,
            onSurface: Color(0xFFF8FAFC), // --text-primary
          ),
          textTheme: GoogleFonts.interTextTheme(
            Theme.of(context).textTheme.apply(
              bodyColor: const Color(0xFFF8FAFC), // --text-primary
              displayColor: const Color(0xFFF8FAFC), // --text-primary
            ),
          ),
          useMaterial3: true,
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF1E293B), // --bg-secondary from Angular
            labelStyle: const TextStyle(color: Color(0xFF94A3B8)), // --text-secondary
            hintStyle: const TextStyle(color: Color(0xFF64748B)), // --text-muted
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6), // --radius-md
              borderSide: const BorderSide(color: Color(0xFF334155)), // --border-color
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: Color(0xFF334155)), // --border-color
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2), // --accent-primary
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6), // --accent-primary
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6), // --radius-md
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600, // 600 weight from styles.css
                fontSize: 15,
              ),
            ),
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFF1E293B), // --bg-secondary
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // --radius-lg
              side: const BorderSide(color: Color(0xFF334155)), // --border-color
            ),
            margin: EdgeInsets.zero,
          ),
        ),
        home: Consumer<AuthService>(
          builder: (context, auth, _) {
            // Check auth state
            return auth.isAuthenticated ? HomeScreen() : LoginScreen();
          },
        ),
      ),
    );
  }
}
