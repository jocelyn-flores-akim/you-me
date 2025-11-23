import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:you/service/auth/loginorregister.dart';
import 'package:you/pages/home_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(stream: FirebaseAuth.instance.authStateChanges(),
       builder: (context, snapshot) {
        //user is logged in 
        if (snapshot.hasData) {
          return  HomePage();
        }
        //usser is not logged in
        else {
          return const Loginorregister();
        }
       }
      ),
    );
  }
}