// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// page colors
const Main_green = Color(0xFF1A4D3C);
const Link_green = Color(0xFF2E735A);
const Page_color = Color(0xFFE9F2EC);
const Dark_text = Color(0xFF0F241C);
const Grey_text = Color(0xFF5B6B64);
const Border_color = Color(0xFFD5E0DA);

class Login_page extends StatelessWidget {
  const Login_page({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Page_color,

      // top bar
      appBar: AppBar(
        backgroundColor: Page_color,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {},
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
        // scroll when keyboard opens
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 50, 25, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // round logo
              const Center(
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: Main_green,
                  child: Icon(Icons.landscape, color: Colors.white, size: 52),
                ),
              ),
              const SizedBox(height: 20),

              // headings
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
              const SizedBox(height: 34),

              // email box
              TextField(
                keyboardType: TextInputType.emailAddress,
                decoration: Input_style(
                  Label: 'Email',
                  Hint: 'traveler@example.com',
                  Start_icon: Icons.mail_outline,
                ),
              ),
              const SizedBox(height: 18),

              // password box
              TextField(
                obscureText: true,
                decoration: Input_style(
                  Label: 'Password',
                  Hint: 'Enter password',
                  Start_icon: Icons.lock_outline,
                  End_icon: IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.visibility_outlined,
                      color: Grey_text,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // forgot link
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(color: Link_green, fontSize: 15),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // sign in button
              FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: Main_green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Sign In', style: TextStyle(fontSize: 15)),
              ),
              const SizedBox(height: 18),

              // new user row
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'New here?',
                    style: TextStyle(color: Grey_text, fontSize: 15),
                  ),
                  TextButton(
                    onPressed: () {},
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