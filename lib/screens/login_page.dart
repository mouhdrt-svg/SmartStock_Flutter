// lib/screens/login_page.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
// 🛑 Importation de l'écran du tableau de bord après connexion réussie
import 'dashboard_screen.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> login() async {
    // Vérification simple de non-vide
    if (emailController.text.trim().isEmpty || passwordController.text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Veuillez entrer votre email et votre mot de passe.")),
      );
      return;
    }

    setState(() => isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (!mounted) return;
      // 🛑 En cas de succès, naviguer vers DashboardScreen
      Navigator.pushReplacement (
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      // Affichage des messages d'erreur de Firebase en français
      String errorMessage = "Erreur de connexion. Veuillez réessayer.";
      if (e.code == 'user-not-found') {
        errorMessage = "Aucun utilisateur trouvé pour cet email.";
      } else if (e.code == 'wrong-password') {
        errorMessage = "Mot de passe incorrect.";
      } else if (e.code == 'invalid-email') {
        errorMessage = "Le format de l'email est invalide.";
      } else {
        errorMessage = "Erreur: ${e.message}";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ $errorMessage")),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Couleurs du thème
    const Color darkBlue = Color(0xFF0D1B2A); // Arrière-plan principal
    const Color smartGreen = Color(0xFF4CAF50); // Couleur d'accentuation
    const Color whiteColor = Colors.white;

    return Scaffold(
      backgroundColor: darkBlue,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: smartGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.inventory_2 , size: 60, color: whiteColor ),
              ),
              const SizedBox(height: 20),
              const Text(
                "SmartStock",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold ,
                  color: smartGreen,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Système de Gestion d'Inventaire Intelligent",
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70
                ),
              ),
              const SizedBox(height: 40),
              // Champ Email
              TextField(
                controller: emailController,
                // Aligner le texte à gauche (standard LTR)
                textAlign: TextAlign.left,
                style: const TextStyle(color: Colors.black87 ),
                decoration: InputDecoration(
                  labelText: "Email",
                  labelStyle: const TextStyle(color: Colors.black54 ),
                  prefixIcon: const Icon(Icons.email_outlined , color: smartGreen),
                  filled: true,
                  fillColor: whiteColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none ,
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              // Champ Mot de Passe
              TextField(
                controller: passwordController,
                obscureText: true,
                // Aligner le texte à gauche (standard LTR)
                textAlign: TextAlign.left,
                style: const TextStyle(color: Colors.black87 ),
                decoration: InputDecoration(
                  labelText: "Mot de passe",
                  labelStyle: const TextStyle(color: Colors.black54 ),
                  prefixIcon: const Icon(Icons.lock_outline , color: smartGreen),
                  filled: true,
                  fillColor: whiteColor ,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none ,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              // Bouton de Connexion
              isLoading
                  ? const CircularProgressIndicator(color: smartGreen)
                  : ElevatedButton(
                onPressed: login,
                style: ElevatedButton.styleFrom (
                  backgroundColor: smartGreen,
                  foregroundColor: whiteColor ,
                  minimumSize: const Size(double.infinity , 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),),
                ),
                child: const Text("Se connecter", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold ),),
              ),
            ],
          ),
        ),
      ),
    );
  }
}