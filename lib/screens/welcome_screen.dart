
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            child: Column(
              children: [
                // Language selector
                Align(
                  alignment: Alignment.centerRight,
                  child: DropdownButton<Locale>(
                    value: currentLocale,
                    underline: const SizedBox(),
                    icon: const Icon(
                      Icons.language,
                      color: Color(0xFF287A3D),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: Locale('en'),
                        child: Text('ENG'),
                      ),
                      DropdownMenuItem(
                        value: Locale('am'),
                        child: Text('አማ'),
                      ),
                    ],
                    onChanged: (locale) {
                      if (locale != null) {
                        onLanguageChanged(locale);
                      }
                    },
                  ),
                ),

                const SizedBox(height: 25),

                // AgroCare logo
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Image.asset(
  'assets/images/AgroCare Smart Farming Diagnostics Logo.png',
                    height: 240,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 25),

                Text(
                  l10n.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                    height: 1.7,
                  ),
                ),

                const SizedBox(height: 25),

                // App features
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildFeature(
                      Icons.eco_outlined,
                      'Crop Health',
                    ),
                    _buildFeature(
                      Icons.document_scanner_outlined,
                      'AI Diagnosis',
                    ),
                    _buildFeature(
                      Icons.lightbulb_outline,
                      'Expert Advice',
                    ),
                  ],
                ),

                const SizedBox(height: 35),

                // Get started button
                SizedBox(
                  width: double.infinity,
                  height: 58,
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
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.getStarted,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.arrow_forward),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  l10n.welcomeFooter,
                  textAlign: TextAlign.center,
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
      ),
    );
  }

  Widget _buildFeature(IconData icon, String title) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFE5F1E5),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF287A3D),
            size: 25,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF315B39),
          ),
        ),
      ],
    );
  }
}
