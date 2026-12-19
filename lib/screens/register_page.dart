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
import 'login_page.dart';

class Register_page extends StatefulWidget {
  const Register_page({super.key});

  @override
  State<Register_page> createState() => _Register_pageState();
}

// state for the sign up form
class _Register_pageState extends State<Register_page> {
  // form key and the four controllers
  final _Form_key = GlobalKey<FormState>();
  final _Name_ctrl = TextEditingController();
  final _Email_ctrl = TextEditingController();
  final _Password_ctrl = TextEditingController();
  final _Confirm_ctrl = TextEditingController();
  final _Service = FirebaseService();

  // eye toggles, loading flag, and offline banner state
  bool _Obscure_password = true;
  bool _Obscure_confirm = true;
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
    _Name_ctrl.dispose();
    _Email_ctrl.dispose();
    _Password_ctrl.dispose();
    _Confirm_ctrl.dispose();
    super.dispose();
  }

  // friendly messages for sign up errors
  String _Map_register_error(Object error) {
    if (error is SocketException) {
      return 'Internet connection required to create an account.';
    }
    if (error is TimeoutException) {
      return 'Registration timed out. Check your connection and try again.';
    }
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'network-request-failed':
          return 'Internet connection required to create an account.';
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'weak-password':
          return 'Choose a stronger password (at least 6 characters).';
        default:
          return error.message ?? 'Could not create account.';
      }
    }
    return 'Could not create account. Please try again.';
  }

  // check the form then create the account
  Future<void> _Create_account() async {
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

      await context.read<App_provider>().Register(
        Full_name: _Name_ctrl.text.trim(),
        Email: _Email_ctrl.text.trim(),
        Password: _Password_ctrl.text,
      );

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Discover_page()),
            (_) => false,
      );
    } catch (err) {
      if (!mounted) return;
      setState(() => _Error_text = _Map_register_error(err));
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
        title: const Text(
          'Create Account',
          style: TextStyle(
            color: Dark_text,
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 20, 25, 24),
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

                const Text(
                  'Join LankaTrail to save places and plan trips',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Grey_text, fontSize: 14.5),
                ),
                const SizedBox(height: 22),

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

                // full name
                TextFormField(
                  controller: _Name_ctrl,
                  textCapitalization: TextCapitalization.words,
                  enabled: !_Submitting,
                  decoration: Input_style(
                    Label: 'Full Name',
                    Hint: 'Kasun Perera',
                    Start_icon: Icons.person_outline,
                  ),
                  validator: (val) {
                    if ((val ?? '').trim().isEmpty) return 'Enter your name.';
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                // email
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

                // password, at least 6 characters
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
                    if ((val ?? '').length < 6) {
                      return 'Use at least 6 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                // has to match the password
                TextFormField(
                  controller: _Confirm_ctrl,
                  obscureText: _Obscure_confirm,
                  enabled: !_Submitting,
                  decoration: Input_style(
                    Label: 'Confirm Password',
                    Hint: 'Re-enter password',
                    Start_icon: Icons.lock_outline,
                    End_icon: IconButton(
                      onPressed: () => setState(
                            () => _Obscure_confirm = !_Obscure_confirm,
                      ),
                      icon: Icon(
                        _Obscure_confirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Grey_text,
                      ),
                    ),
                  ),
                  validator: (val) {
                    if (val != _Password_ctrl.text) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                // create account button
                FilledButton(
                  onPressed: _Submitting ? null : _Create_account,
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
                      : const Text(
                    'Create Account',
                    style: TextStyle(fontSize: 15),
                  ),
                ),
                const SizedBox(height: 18),

                // link back to sign in
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Already have an account?',
                      style: TextStyle(color: Grey_text, fontSize: 15),
                    ),
                    TextButton(
                      onPressed: _Submitting
                          ? null
                          : () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const Login_page(),
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.only(left: 5),
                      ),
                      child: const Text(
                        'Sign In',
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

  // shared box style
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