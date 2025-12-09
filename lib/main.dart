import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:you/service/auth/auth_gate.dart';
import 'package:you/firebase_options.dart';
import 'package:you/pages/profile_page.dart';
import 'package:you/themes/theme_provider.dart';
import 'package:you/pages/intro_video_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp( (ChangeNotifierProvider(create: (context) => ThemeProvider(),
  child: const MyApp(),
  )));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const IntroVideoPage(),
      theme: Provider.of<ThemeProvider>(context).themeData,
      // Désactive l'animation entre thèmes pour éviter les erreurs de TextStyle.lerp
      themeAnimationDuration: Duration.zero,
      routes: {
        '/profile': (context) => const ProfilePage(),
      },
    );
     
  }
}
