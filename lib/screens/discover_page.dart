// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// same colors as login
import 'login_page.dart';

class Discover_page extends StatelessWidget {
  const Discover_page({super.key});

  // place list
  static const Places = [
    (Name: 'Sigiriya', Tag: 'Cultural', Photo: 'sigiriya.jpg'),
    (Name: 'Ella', Tag: 'Highlands', Photo: 'ella.jpg'),
    (Name: 'Galle Fort', Tag: 'Heritage', Photo: 'galle_fort.jpg'),
    (Name: 'Mirissa', Tag: 'Coastal', Photo: 'mirissa.jpg'),
    (Name: 'Nuwara Eliya', Tag: 'Tea Country', Photo: 'nuwara_eliya.jpg'),
    (Name: 'Kandy', Tag: 'Cultural', Photo: 'kandy.jpg'),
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
        centerTitle: false,
        titleSpacing: 0,
        shape: const Border(bottom: BorderSide(color: Border_color)),
        leading: IconButton(
          onPressed: () {},
          icon: const Icon(Icons.arrow_back_ios_new, color: Dark_text, size: 20),
        ),
        title: const Row(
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
        actions: [
          // profile button
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              onPressed: () {},
              style: IconButton.styleFrom(backgroundColor: Page_color),
              icon: const Icon(Icons.person_outline, color: Main_green),
            ),
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(25, 28, 25, 20),
        children: [
          // headings
          const Text(
            'Explore Sri Lanka',
            style: TextStyle(
              color: Dark_text,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Discover beautiful places around you.',
            style: TextStyle(color: Grey_text, fontSize: 14.5),
          ),
          const SizedBox(height: 18),

          // search box
          TextField(
            decoration: InputDecoration(
              hintText: 'Search destinations...',
              hintStyle: const TextStyle(color: Grey_text),
              prefixIcon: const Icon(Icons.search, color: Grey_text),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Border_color),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Main_green, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Popular Destinations',
            style: TextStyle(
              color: Dark_text,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          // two column grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: Places.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              mainAxisExtent: 122,
            ),
            itemBuilder: (context, Index) {
              final Place = Places[Index];
              return Place_card(Place.Name, Place.Tag, Place.Photo);
            },
          ),
        ],
      ),

      // bottom menu
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (Index) {},
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Main_green,
        unselectedItemColor: Grey_text,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
          BottomNavigationBarItem(
            icon: Icon(Icons.work_outline),
            label: 'My Trips',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Saved',
          ),
        ],
      ),
    );
  }

  // one place card
  Widget Place_card(String Name, String Tag, String Photo) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Border_color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Image.asset(
              'assets/images/$Photo',
              fit: BoxFit.cover,
              // shown if photo missing
              errorBuilder: (context, Error, Stack) =>
              const Icon(Icons.image_outlined, color: Grey_text),
            ),
          ),
          SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Dark_text,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // place type tag
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Page_color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Link_green,
                          size: 11,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          Tag,
                          style: const TextStyle(
                            color: Link_green,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}