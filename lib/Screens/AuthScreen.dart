import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/PresenceService.dart';
import 'package:flutter_application_1/Screens/WelcomeScreen.dart';
import 'SignUpScreen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  static Future<void> openAfterAuth(
    BuildContext context, {
    bool replace = true,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (doc.exists) PresenceService.start();
    final route = MaterialPageRoute(
      builder: (context) => doc.exists
          ? WelcomeScreen(name: doc.data()!['name'])
          : Signupscreen(),
    );
    if (replace) {
      Navigator.pushReplacement(context, route);
    } else {
      Navigator.push(context, route);
    }
  }

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (FirebaseAuth.instance.currentUser != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AuthScreen.openAfterAuth(context, replace: false);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
    });
    try {
      _isLogin
          ? await FirebaseAuth.instance.signInWithEmailAndPassword(
              email: _emailController.text,
              password: _passwordController.text,
            )
          : await FirebaseAuth.instance.createUserWithEmailAndPassword(
              email: _emailController.text,
              password: _passwordController.text,
            );
      if (!mounted) return;
      await AuthScreen.openAfterAuth(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(await _messageFor(e))));
    } finally {
      if (mounted)
        setState(() {
          _busy = false;
        });
    }
  }

  Future<String> _messageFor(FirebaseAuthException e) async {
    switch (e.code) {
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'Email has an account. Sign in.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'network-request-failed':
        return 'No internet. Try again.';
      default:
        return e.message ?? 'Something went wrong.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isLogin ? 'Sign In' : 'Create Account';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: EdgeInsetsGeometry.all(10),
          child: Column(
            spacing: 10,
            children: [
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                validator: Validators.validateEmail,
              ),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                validator: Validators.validatePassword,
              ),
              ElevatedButton(
                onPressed: () => _submit(),
                child: _busy ? const CircularProgressIndicator() : Text(title),
              ),
              TextButton(
                onPressed: () => setState(() => _isLogin = !_isLogin),
                child: Text(
                  _isLogin
                      ? 'No account? Create one'
                      : 'Have an account? Sign in',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
