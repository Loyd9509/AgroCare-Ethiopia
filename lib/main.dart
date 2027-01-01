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
}

class AgroCareApp extends StatelessWidget {
  const AgroCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgroCare',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF287A3D)),
        useMaterial3: true,
      ),
      home: const WelcomeScreen(),
    );
  }
}
