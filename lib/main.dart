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
      builder: (context, child) {
  return ScaffoldMessenger(
    child: child!,
  );
},
      debugShowCheckedModeBanner: false,
      title: 'AgroCare',
      locale: _locale,
      localizationsDelegates: const [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF287A3D),
        ),
        useMaterial3: true,
      ),
      home: WelcomeScreen(
        onLanguageChanged: changeLanguage,
      ),
    );
  }
}