import 'package:flutter/material.dart';
import 'package:you/service/auth/auth_service.dart';
import 'package:you/composant/boutton.dart';
import 'package:you/composant/champ.dart';

class Loginpage extends StatelessWidget {
  final void Function()? onTap;

  const Loginpage({super.key, required this.onTap});

  // Méthode statique pour la connexion (on passe tout ce qu'il faut)
  static Future<void> _login(
    BuildContext context,
    TextEditingController emailController,
    TextEditingController passwordController,
  ) async {
    final authService = AuthService();

    try {
      await authService.signInWithEmailPassword(
        emailController.text.trim(),
        passwordController.text,
      );

      // Connexion réussie → tu peux naviguer ou rien faire (selon ton flow)
      // Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      // Le context est toujours valide ici car showDialog est synchro
      if (!context.mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: const Text("Erreur de connexion"),
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // On crée les controllers ici (ils seront disposés automatiquement par Flutter)
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final focusNode = FocusNode();

    // Nettoyage automatique quand la page est retirée
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                // Logo
                Icon(
                  Icons.android,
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
                const SizedBox(height: 55),

                // Messages
                Text(
                  "HELLO AGAIN !",
                  style: TextStyle(
                    fontFamily: 'bebasneue',
                    color: Theme.of(context).colorScheme.inversePrimary,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "bon retour tu nous as manqué",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.inversePrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 30),

                // Champs
                Champ(
                  hintText: "Email",
                  obscureText: false,
                  controller: emailController,
                  focusNode: focusNode,
                ),
                const SizedBox(height: 10),
                Champ(
                  hintText: "Password",
                  obscureText: true,
                  controller: passwordController,
                  focusNode: focusNode,
                ),
                const SizedBox(height: 20),

                // Bouton Login
                Boutton(
                  text: "Login",
                  onTap: () => _login(context, emailController, passwordController),
                ),
                const SizedBox(height: 30),

                // Lien inscription
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "pas de compte ?",
                      style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: onTap,
                      child: Text(
                        "Inscrivez-vous",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}