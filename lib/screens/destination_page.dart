// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// same colors as login
import 'login_page.dart';

const Gold_color = Color(0xFFDDA85C);
const Cream_color = Color(0xFFFBF1E4);

class Destination_page extends StatelessWidget {
  // filled by the tapped place
  final String Name;
  final String Tag;
  final String Photo;
  final String Province;
  final String Best_time;
  final String About;

  const Destination_page({
    super.key,
    required this.Name,
    required this.Tag,
    required this.Photo,
    required this.Province,
    required this.Best_time,
    required this.About,
  });

  @override
  Widget build(BuildContext context) {
    final Screen_height = MediaQuery.sizeOf(context).height;

    // white status icons
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // big photo
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: Screen_height * 0.55,
              child: Image.asset(
                'assets/images/$Photo',
                fit: BoxFit.cover,
                errorBuilder: (context, Error, Stack_trace) => const ColoredBox(
                  color: Main_green,
                  child: Icon(Icons.image_outlined, color: Colors.white),
                ),
              ),
            ),

            // details sheet
            Positioned.fill(
              top: Screen_height * 0.52,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(25, 24, 25, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // name and tag
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              Name,
                              style: const TextStyle(
                                color: Dark_text,
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Info_pill(
                            Page_color,
                            Text(
                              Tag,
                              style: const TextStyle(color: Main_green),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // province
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Link_green,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            Province,
                            style: const TextStyle(color: Grey_text),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // best season
                      Info_pill(
                        Cream_color,
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              color: Gold_color,
                              size: 16,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'Best time: $Best_time',
                              style: const TextStyle(color: Dark_text),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // description
                      Text(
                        About,
                        style: const TextStyle(
                          color: Grey_text,
                          fontSize: 14.5,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // top buttons
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Round_button(
                      Icons.arrow_back,
                      Dark_text,
                          () => Navigator.maybePop(context),
                    ),
                    Info_pill(
                      Colors.white,
                      const Text(
                        'Destination Details',
                        style: TextStyle(
                          color: Dark_text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Round_button(Icons.favorite, Gold_color, () {}),
                  ],
                ),
              ),
            ),
          ],
        ),

        // bottom buttons
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Border_color)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(25, 16, 25, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.favorite_border),
                      label: const Text('Saved'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Main_green,
                        side: const BorderSide(color: Main_green),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.add),
                      label: const Text('Plan a Trip'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Main_green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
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
      ),
    );
  }

  // rounded label
  Widget Info_pill(Color Fill, Widget Content) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Fill,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Content,
    );
  }

  // circle icon button
  Widget Round_button(IconData Symbol, Color Tint, VoidCallback On_tap) {
    return IconButton(
      onPressed: On_tap,
      style: IconButton.styleFrom(backgroundColor: Colors.white),
      icon: Icon(Symbol, color: Tint),
    );
  }
}