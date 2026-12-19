// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_provider.dart';
import '../firebase_service.dart';
import 'discover_page.dart';
import 'register_page.dart';

// colors used on every page
const Main_green = Color(0xFF1A4D3C);
const Link_green = Color(0xFF2E735A);
const Page_color = Color(0xFFE9F2EC);
const Dark_text = Color(0xFF0F241C);
const Grey_text = Color(0xFF5B6B64);
const Border_color = Color(0xFFD5E0DA);

class Login_page extends StatefulWidget {
  const Login_page({super.key});

  @override
  State<Login_page> createState() => _Login_pageState();
}

// state for the login form
class _Login_pageState extends State<Login_page> {
  // form key and the two controllers
  final _Form_key = GlobalKey<FormState>();
  final _Email_ctrl = TextEditingController();
  final _Password_ctrl = TextEditingController();
  final _Service = FirebaseService();

  // eye toggle, loading flag, and offline banner state
  bool _Obscure_password = true;
  bool _Submitting = false;
  bool _Is_offline = false;
  String? _Error_text;

  @override
  void initState() {
    super.initState();
    _Check_connection();
  }

  // refresh top offline banner
  Future<void> _Check_connection() async {
    final online = await _Service.hasInternet();
    if (!mounted) return;
    setState(() => _Is_offline = !online);
  }

  // free the controllers
  @override
  void dispose() {
    _Email_ctrl.dispose();
    _Password_ctrl.dispose();
    super.dispose();
  }

  // turn firebase errors into short messages
  String _Map_auth_error(Object error) {
    if (error is SocketException) {
      return 'Internet connection required to sign in.';
    }
    if (error is TimeoutException) {
      return 'Sign-in timed out. Check your connection and try again.';
    }
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'network-request-failed':
          return 'Internet connection required to sign in.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email or password is incorrect.';
        case 'too-many-requests':
          return 'Too many attempts. Wait a moment and try again.';
        default:
          return error.message ?? 'Could not sign in.';
      }
    }
    return 'Could not sign in. Please try again.';
  }

  // check the form, check internet, then log in
  Future<void> _Sign_in() async {
    if (_Submitting) return;
    if (!_Form_key.currentState!.validate()) return;

    setState(() {
      _Error_text = null;
      _Submitting = true;
    });

    try {
      final online = await _Service.hasInternet();
      if (!online) {
        throw const SocketException('Offline');
      }

      await context.read<App_provider>().Login(
        Email: _Email_ctrl.text.trim(),
        Password: _Password_ctrl.text,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Discover_page()),
      );
    } catch (err) {
      if (!mounted) return;
      setState(() => _Error_text = _Map_auth_error(err));
      _Check_connection();
    } finally {
      if (mounted) setState(() => _Submitting = false);
    }
  }

  // send reset link to the typed email
  Future<void> _Send_reset_email() async {
    final email = _Email_ctrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _Error_text = 'Enter your email first to reset password.');
      return;
    }

    setState(() {
      _Error_text = null;
      _Submitting = true;
    });

    try {
      if (!await _Service.hasInternet()) {
        throw const SocketException('Offline');
      }
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: email)
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Password reset email sent.')),
        );
    } catch (err) {
      if (!mounted) return;
      setState(() => _Error_text = _Map_auth_error(err));
      _Check_connection();
    } finally {
      if (mounted) setState(() => _Submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Page_color,
      appBar: AppBar(
        backgroundColor: Page_color,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        centerTitle: true,
        leading: IconButton(
          onPressed: _Submitting ? null : () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back, color: Dark_text),
        ),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.landscape, color: Main_green, size: 26),
            SizedBox(width: 8),
            Text(
              'LankaTrail',
              style: TextStyle(
                color: Dark_text,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 42, 25, 24),
          child: Form(
            key: _Form_key,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // offline warning banner
                if (_Is_offline)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBEAEA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE5B8B8)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wifi_off,
                          color: Color(0xFFB84747),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Please be online, you are offline.',
                            style: TextStyle(
                              color: Color(0xFFB84747),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _Submitting ? null : _Check_connection,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Retry',
                            style: TextStyle(
                              color: Color(0xFFB84747),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const Center(
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: Main_green,
                    child: Icon(Icons.landscape, color: Colors.white, size: 52),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Welcome back',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Dark_text,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sign in to plan Sri Lanka',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Grey_text, fontSize: 15),
                ),
                const SizedBox(height: 26),

                // red box for error messages
                if (_Error_text != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBEAEA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE5B8B8)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFB84747),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _Error_text!,
                            style: const TextStyle(
                              color: Color(0xFFB84747),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // email field
                TextFormField(
                  controller: _Email_ctrl,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !_Submitting,
                  decoration: Input_style(
                    Label: 'Email',
                    Hint: 'traveler@example.com',
                    Start_icon: Icons.mail_outline,
                  ),
                  validator: (val) {
                    final text = (val ?? '').trim();
                    if (text.isEmpty) return 'Enter your email.';
                    if (!text.contains('@')) return 'Enter a valid email.';
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                // password field
                TextFormField(
                  controller: _Password_ctrl,
                  obscureText: _Obscure_password,
                  enabled: !_Submitting,
                  decoration: Input_style(
                    Label: 'Password',
                    Hint: 'Enter password',
                    Start_icon: Icons.lock_outline,
                    End_icon: IconButton(
                      onPressed: () => setState(
                            () => _Obscure_password = !_Obscure_password,
                      ),
                      icon: Icon(
                        _Obscure_password
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Grey_text,
                      ),
                    ),
                  ),
                  validator: (val) {
                    if ((val ?? '').isEmpty) return 'Enter your password.';
                    return null;
                  },
                ),
                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _Submitting ? null : _Send_reset_email,
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(color: Link_green, fontSize: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // sign in button, spinner while loading
                FilledButton(
                  onPressed: _Submitting ? null : _Sign_in,
                  style: FilledButton.styleFrom(
                    backgroundColor: Main_green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _Submitting
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('Sign In', style: TextStyle(fontSize: 15)),
                ),
                const SizedBox(height: 18),

                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'New here?',
                      style: TextStyle(color: Grey_text, fontSize: 15),
                    ),
                    TextButton(
                      onPressed: _Submitting
                          ? null
                          : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Register_page(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.only(left: 5),
                      ),
                      child: const Text(
                        'Create Account',
                        style: TextStyle(
                          color: Main_green,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // same box style for both fields
  InputDecoration Input_style({
    required String Label,
    required String Hint,
    required IconData Start_icon,
    Widget? End_icon,
  }) {
    final Box_border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Border_color),
    );

    return InputDecoration(
      labelText: Label,
      hintText: Hint,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: const TextStyle(color: Grey_text),
      hintStyle: const TextStyle(color: Grey_text),
      prefixIcon: Icon(Start_icon, color: Grey_text),
      suffixIcon: End_icon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18),
      enabledBorder: Box_border,
      focusedBorder: Box_border.copyWith(
        borderSide: const BorderSide(color: Main_green, width: 1.5),
      ),
    );
  }
}