// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// same colors as login
import 'login_page.dart';

class Add_trip_page extends StatelessWidget {
  const Add_trip_page({super.key});

  // dropdown places
  static const Places = [
    'Sigiriya',
    'Ella',
    'Galle Fort',
    'Mirissa',
    'Nuwara Eliya',
    'Kandy',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Page_color,

      // top bar
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        centerTitle: true,
        shape: const Border(bottom: BorderSide(color: Border_color)),
        leading: IconButton(
          onPressed: () {},
          icon: const Icon(Icons.arrow_back, color: Dark_text),
        ),
        title: const Text(
          'Create Your Trip',
          style: TextStyle(
            color: Dark_text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
        child: Column(
          children: [
            // trip title
            TextFormField(
              decoration: Box_style('Trip Title', Hint: 'e.g., Ella Holiday'),
            ),
            const SizedBox(height: 16),

            // destination list
            DropdownButtonFormField<String>(
              initialValue: 'Ella',
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: Grey_text),
              decoration: Box_style('Destination'),
              items: [
                for (final Place in Places)
                  DropdownMenuItem(value: Place, child: Text(Place)),
              ],
              onChanged: (Value) {},
            ),
            const SizedBox(height: 16),

            // two date boxes
            Row(
              children: [
                Expanded(child: Date_box('Start Date', '2026-12-20')),
                const SizedBox(width: 14),
                Expanded(child: Date_box('End Date', '2026-12-23')),
              ],
            ),
            const SizedBox(height: 16),

            // budget
            TextFormField(
              initialValue: '35000',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: Box_style(
                'Budget (LKR)',
                Start_icon: const Icon(
                  Icons.payments_outlined,
                  color: Grey_text,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // notes
            TextFormField(
              minLines: 4,
              maxLines: 4,
              decoration: Box_style(
                'Travel Notes',
                Hint: 'Visit Nine Arch Bridge...',
              ),
            ),
          ],
        ),
      ),

      // save button
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Border_color)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                backgroundColor: Main_green,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Save Trip', style: TextStyle(fontSize: 15)),
            ),
          ),
        ),
      ),
    );
  }

  // date field
  Widget Date_box(String Label, String Value) {
    return TextFormField(
      initialValue: Value,
      readOnly: true,
      decoration: Box_style(
        Label,
        End_icon: const Icon(Icons.calendar_month, color: Grey_text),
      ),
    );
  }

  // shared box style
  InputDecoration Box_style(
      String Label, {
        String? Hint,
        Widget? Start_icon,
        Widget? End_icon,
      }) {
    final Box_border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFF9AAAA2)),
    );

    return InputDecoration(
      labelText: Label,
      hintText: Hint,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: const TextStyle(color: Grey_text),
      hintStyle: const TextStyle(color: Grey_text),
      prefixIcon: Start_icon,
      suffixIcon: End_icon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      enabledBorder: Box_border,
      focusedBorder: Box_border.copyWith(
        borderSide: const BorderSide(color: Main_green, width: 1.5),
      ),
    );
  }
}