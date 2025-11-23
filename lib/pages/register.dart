import 'package:flutter/material.dart';
import 'package:you/service/auth/auth_service.dart';
import 'package:you/composant/boutton.dart';
import 'package:you/composant/champ.dart';

class Register extends StatelessWidget {
   final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confpaController = TextEditingController();

  // clique pour connexion
  final void Function()? onTap;
   Register({super.key, required this.onTap});

   void register(BuildContext context) {
    // get authh service 
    final _auth = AuthService();

    // passwords match-> create user
    if (_passwordController.text == _confpaController.text) {
      try {
        _auth.signUpWithEmailPassword(_emailController.text, _confpaController.text);
      } catch (e) {
        showDialog(context: context,
       builder: (context) => AlertDialog(title: Text(e.toString()),),);
      }
    }
    //passwords dont match -> show error to user to fix
    else{
       showDialog(context: context,
       builder: (context) => AlertDialog(title: Text("Belelou t'as loupé 😈"),),);
    }
   }
     FocusNode myFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(mainAxisAlignment: MainAxisAlignment.center,
        children: [
        // logo
        // logo
        Icon(Icons.android,
        size: 100,
        color: Theme.of(context).colorScheme.inversePrimary,
        shadows: ([
            Shadow(
              blurRadius: 2.0,
              color: Colors.deepPurple,
              offset: Offset(2.0, 2.0),
            ),
          ]
        ),
        ),
                 const SizedBox(height: 55,),
         //bienvenue message retour
        Text("HELLO AMIDJIN !", style:  TextStyle( 
          fontFamily: 'bebasneue',
          color: Theme.of(context).colorScheme.inversePrimary,
          fontSize: 36,
          fontWeight: FontWeight.bold,
          ),),
        const SizedBox(height: 5,),
      
        //bienvenue message retour
        Text("Nous allons creer votre compte",style: TextStyle(
          color: Theme.of(context).colorScheme.inversePrimary,
          fontSize: 16,
        ),),
        const SizedBox(height: 30,),
        // const SizedBox(height: 10,),
        //email champ
        Champ(
          focusNode: myFocusNode,
          hintText: "Email",
          obscureText: false,
          controller: _emailController,
        ),

        const SizedBox(height:10,),

        //textfield passw
        Champ(hintText: "Mot de passe",
        focusNode: myFocusNode,
        obscureText: true,
        controller: _passwordController,
        ),

        const SizedBox(height:10,),

        //textfield conf passw
        Champ(hintText: "Confirm ton Mot de passe",
        obscureText: true,
        controller: _confpaController,
        focusNode: myFocusNode,
        ),
        const SizedBox(height: 15,),
      //login button
      Boutton(
        text: "Inscription",
        onTap: () => register(context),
      ),
      const SizedBox(height: 20,),
      // register now
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Vous aviez deja un compte ?",
          style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text("Connectez vous",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
            ),
          ),
        ],
      )
      ],
      ),
    );
  }
}