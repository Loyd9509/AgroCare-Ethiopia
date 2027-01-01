<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://oaexzuiblmahqyjakcxq.supabase.co',
    publishableKey: 'sb_publishable_O-1JJ0TcaZjqNnjFuKLijA_HldcCXFM',
  );

  runApp(const AgroCareApp());
=======
import 'package:material_ui/material_ui.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'screens/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final savedLanguage = prefs.getString('languageCode') ?? 'en';

  runApp(
    AgroCareApp(
      initialLocale: Locale(savedLanguage),
    ),
  );
>>>>>>> origin/feature/simera-frontend
}

class AgroCareApp extends StatefulWidget {
  final Locale initialLocale;

  const AgroCareApp({
    super.key,
    required this.initialLocale,
  });

  @override
  State<AgroCareApp> createState() => _AgroCareAppState();
}

class _AgroCareAppState extends State<AgroCareApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
  }

  Future<void> changeLanguage(Locale locale) async {
    setState(() {
      _locale = locale;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgroCare',
<<<<<<< HEAD
=======
      locale: _locale,
      localizationsDelegates: const [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
],
      supportedLocales: AppLocalizations.supportedLocales,
>>>>>>> origin/feature/simera-frontend
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF287A3D)),
        useMaterial3: true,
      ),
<<<<<<< HEAD
      home: const WelcomeScreen(),
=======
      home: WelcomeScreen(
        onLanguageChanged: changeLanguage,
      ),
>>>>>>> origin/feature/simera-frontend
    );
  }
}
