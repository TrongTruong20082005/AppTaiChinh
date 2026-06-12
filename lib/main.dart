import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/local/sqlite_database.dart';
import 'presentation/providers/app_provider.dart';
import 'presentation/providers/language_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/screens/auth/splash_screen.dart';
import 'firebase_options.dart';

class FirebaseBootStatus {
  static bool initialized = false;
  static String? errorMessage;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseBootStatus.initialized = true;
  } catch (error) {
    FirebaseBootStatus.initialized = false;
    FirebaseBootStatus.errorMessage = error.toString();
  }

  await SqliteDatabase.instance.initialize();

  runApp(const Nhom11App());
}

class Nhom11App extends StatelessWidget {
  const Nhom11App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, _) {
          return MaterialApp(
            title: languageProvider.isEnglish ? 'Smart Finance' : 'Tài chính thông minh',
            locale: Locale(languageProvider.currentCode),
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
