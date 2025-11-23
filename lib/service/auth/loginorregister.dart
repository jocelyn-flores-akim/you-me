import 'package:flutter/material.dart';
import 'package:you/pages/loginpage.dart';
import 'package:you/pages/register.dart';

class Loginorregister extends StatefulWidget {
  const Loginorregister({super.key});

  @override
  State<Loginorregister> createState() => _LoginorregisterState();
}

class _LoginorregisterState extends State<Loginorregister> {
  //initiale qui montre page de connexion
  bool showLoginpage = true;
  //toggle between login and register page 
  void togglePages() {
    setState(() {
      showLoginpage = !showLoginpage;
    });
  }
  @override
  Widget build(BuildContext context) {
    if (showLoginpage) {
      return Loginpage(
        onTap: togglePages,
      );
    } else {
      return Register(
        onTap: togglePages,
      );

    }
  }
}