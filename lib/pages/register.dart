import 'package:flutter/material.dart';
import 'package:you/service/auth/auth_service.dart';
import 'package:you/composant/boutton.dart';
import 'package:you/composant/champ.dart';

class Register extends StatefulWidget {
  // clique pour connexion
  final void Function()? onTap;
  const Register({super.key, required this.onTap});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confpaController = TextEditingController();
  final FocusNode myFocusNode = FocusNode();
  bool _isLoading = false;

  Future<void> register(BuildContext context) async {
    if (_isLoading) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confpaController.text;

    if (email.isEmpty || password.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Veuillez remplir tous les champs'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Le mot de passe doit contenir au moins 6 caractères'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    // passwords match-> create user
    if (password != confirm) {
      showDialog(
        context: context,
        builder: (context) => const AlertDialog(
          title: Text("Belelou t'as loupé 😈"),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final auth = AuthService();

    try {
      await auth.signUpWithEmailPassword(email, password);
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confpaController.dispose();
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(mainAxisAlignment: MainAxisAlignment.center,
        children: [
        // logo
        // logo
        Icon(Icons.android,
        size: 150,
        color: Theme.of(context).colorScheme.primary,
        shadows: ([
            Shadow(
              blurRadius: 2.0,
              color: Colors.black,
              offset: Offset(2.0, 2.0),
            ),
          ]
        ),
        ),
                 const SizedBox(height: 25,),
         //bienvenue message retour
        Text("HELLO AMIDJIN !", style:  TextStyle( 
          fontFamily: 'bebasneue',
          color: Theme.of(context).colorScheme.surface,
          shadows: ([
            Shadow(
              blurRadius: 2.0,
              color: Colors.black,
              offset: Offset(2.0, 2.0),
            )
          ]),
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
        text: _isLoading ? "Chargement..." : "Inscription",
        onTap: _isLoading ? null : () => register(context),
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
            onTap: widget.onTap,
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