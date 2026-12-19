// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// same colors as login
import 'login_page.dart';

const Delete_red = Color(0xFFC11F1F);

// still a static page, real trip data comes later
class Trip_details_page extends StatelessWidget {
  const Trip_details_page({super.key});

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
          'Trip Details',
          style: TextStyle(
            color: Dark_text,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        // 3 dots menu
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert, color: Dark_text),
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(17),
        children: [
          // trip photo
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/ella.jpg',
              height: 185,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, Error, Stack_trace) => const SizedBox(
                height: 185,
                child: Icon(Icons.image_outlined, color: Grey_text),
              ),
            ),
          ),
          const SizedBox(height: 17),

          // info card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Border_color),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Ella Holiday',
                  style: TextStyle(
                    color: Dark_text,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                // place and dates
                Info_row(Icons.location_on_outlined, Link_green, 'Ella'),
                const SizedBox(height: 8),
                Info_row(
                  Icons.calendar_today_outlined,
                  Grey_text,
                  '2026-12-20 to 2026-12-23',
                ),
                const SizedBox(height: 14),

                // budget box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Page_color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimated Budget',
                        style: TextStyle(color: Grey_text, fontSize: 13),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'LKR 35,000',
                        style: TextStyle(
                          color: Main_green,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 13),

                // notes box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Border_color),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Travel Notes',
                        style: TextStyle(color: Grey_text, fontSize: 13),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Visit Nine Arch Bridge, morning train ride.',
                        style: TextStyle(color: Dark_text, fontSize: 14.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // edit and delete
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Border_color)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Trip'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Main_green,
                      side: const BorderSide(color: Main_green),
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 17),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete Trip'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Delete_red,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // icon with text
  Widget Info_row(IconData Symbol, Color Tint, String Value) {
    return Row(
      children: [
        Icon(Symbol, color: Tint, size: 18),
        const SizedBox(width: 9),
        Text(Value, style: const TextStyle(color: Grey_text, fontSize: 14)),
      ],
    );
  }
}