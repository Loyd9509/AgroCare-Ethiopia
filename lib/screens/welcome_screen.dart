import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final Future<void> Function(Locale) onLanguageChanged;

  const WelcomeScreen({
    super.key,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = Localizations.localeOf(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25),

          child: Column(
            children: [

              Align(
                alignment: Alignment.centerRight,
                child: DropdownButton<Locale>(
                  value: currentLocale,
                  underline: const SizedBox(),
                  icon: const Icon(Icons.language),
                  items: [
                    DropdownMenuItem(
                      value: const Locale('en'),
                      child: Text(l10n.english),
                    ),
                    DropdownMenuItem(
                      value: const Locale('am'),
                      child: Text(l10n.amharic),
                    ),
                  ],
                  onChanged: (locale) {
                    if (locale != null) {
                      onLanguageChanged(locale);
                    }
                  },
                ),
              ),

              const Spacer(),

              const Icon(
                Icons.agriculture,
                size: 110,
                color: Color(0xFF287A3D),
              ),

              const SizedBox(height: 25),

              Text(
                l10n.appName,
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF287A3D),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                l10n.tagline,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                l10n.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF287A3D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    l10n.getStarted,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                l10n.welcomeFooter,
                style: const TextStyle(
                  color: Colors.black45,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}