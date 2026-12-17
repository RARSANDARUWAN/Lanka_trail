// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// same colors as login
import 'login_page.dart';

class Register_page extends StatelessWidget {
  const Register_page({super.key});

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
        // scroll when keyboard opens
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 20, 25, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // intro line
              const Text(
                'Join LankaTrail to save places and plan trips',
                textAlign: TextAlign.center,
                style: TextStyle(color: Grey_text, fontSize: 14.5),
              ),
              const SizedBox(height: 26),

              // name box
              TextField(
                textCapitalization: TextCapitalization.words,
                decoration: Input_style(
                  Label: 'Full Name',
                  Hint: 'Kasun Perera',
                  Start_icon: Icons.person_outline,
                ),
              ),
              const SizedBox(height: 18),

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
                  End_icon: Eye_button(),
                ),
              ),
              const SizedBox(height: 18),

              // confirm box
              TextField(
                obscureText: true,
                decoration: Input_style(
                  Label: 'Confirm Password',
                  Hint: 'Re-enter password',
                  Start_icon: Icons.lock_outline,
                  End_icon: Eye_button(),
                ),
              ),
              const SizedBox(height: 18),

              // create button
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
                child: const Text(
                  'Create Account',
                  style: TextStyle(fontSize: 15),
                ),
              ),
              const SizedBox(height: 18),

              // sign in row
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Already have an account?',
                    style: TextStyle(color: Grey_text, fontSize: 15),
                  ),
                  TextButton(
                    onPressed: () {},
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
    );
  }

  // eye icon
  Widget Eye_button() {
    return IconButton(
      onPressed: () {},
      icon: const Icon(Icons.visibility_outlined, color: Grey_text),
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