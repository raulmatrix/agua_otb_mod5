import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool isLoading = false;
  String? errorMessage;

  Future<void> _loginOrRegister() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final email = emailCtrl.text.trim();
    final password = passCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Ingresa correo y contraseña.';
        isLoading = false;
      });
      return;
    }

    try {
      // Intentar iniciar sesión
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('🔥 FirebaseAuthException code=${e.code}, message=${e.message}');

      if (e.code == 'user-not-found') {
        // Registrar automáticamente si no existe
        try {
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
        } on FirebaseAuthException catch (e2) {
          setState(() {
            errorMessage = e2.message ??
                'No se pudo registrar. Activa Email/Password en Firebase.';
          });
        }
      } else if (e.code == 'operation-not-allowed') {
        setState(() {
          errorMessage =
          'El método Email/Password no está habilitado en Firebase.\nActívalo en Firebase Console → Authentication → Sign-in methods.';
        });
      } else if (e.code == "invalid-credential") {
        setState(() {
          errorMessage =
          'Credenciales inválidas. Verifica tu correo y contraseña.';
        });
      } else {
        setState(() {
          errorMessage = e.message ?? 'Error de autenticación: ${e.code}';
        });
      }
    } catch (e, s) {
      await FirebaseCrashlytics.instance.recordError(e, s);
      setState(() {
        errorMessage = 'Error inesperado, intenta de nuevo.';
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acceso OTB - Cobro de Agua')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (errorMessage != null)
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _loginOrRegister,
                child: isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Ingresar / Registrarse'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
