// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// same colors as login
import 'login_page.dart';

const Heart_color = Color(0xFFE0AC66);

class Saved_page extends StatelessWidget {
  const Saved_page({super.key});

  // sample favourites
  static const Saved_places = [
    (Name: 'Sigiriya', Province: 'Central Province', Photo: 'sigiriya.jpg'),
    (Name: 'Galle Fort', Province: 'Southern Province', Photo: 'galle_fort.jpg'),
    (Name: 'Mirissa', Province: 'Southern Province', Photo: 'mirissa.jpg'),
    (Name: 'Ella', Province: 'Uva Province', Photo: 'ella.jpg'),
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
        toolbarHeight: 70,
        centerTitle: false,
        titleSpacing: 0,
        shape: const Border(bottom: BorderSide(color: Border_color)),
        leading: IconButton(
          onPressed: () {},
          icon: const Icon(Icons.arrow_back_ios_new, color: Dark_text, size: 20),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saved Places',
              style: TextStyle(
                color: Dark_text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Your favourite destinations',
              style: TextStyle(color: Grey_text, fontSize: 13),
            ),
          ],
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // one card per place
          for (final Place in Saved_places)
            Saved_card(Place.Name, Place.Province, Place.Photo),
        ],
      ),

      // bottom menu
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (Index) {},
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Main_green,
        unselectedItemColor: Grey_text,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work_outline),
            label: 'My Trips',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Saved'),
        ],
      ),
    );
  }

  // single saved card
  Widget Saved_card(String Name, String Province, String Photo) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Border_color),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // small photo
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/$Photo',
                width: 62,
                height: 62,
                fit: BoxFit.cover,
                errorBuilder: (context, Error, Stack_trace) => const SizedBox(
                  width: 62,
                  height: 62,
                  child: Icon(Icons.image_outlined, color: Grey_text),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // name and province
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Name,
                    style: const TextStyle(
                      color: Dark_text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Link_green,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        Province,
                        style: const TextStyle(color: Grey_text, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // heart button
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.favorite, color: Heart_color, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}