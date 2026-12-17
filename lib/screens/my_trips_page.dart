// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// same colors as login
import 'login_page.dart';

class My_trips_page extends StatelessWidget {
  const My_trips_page({super.key});

  // sample trips
  static const Trips = [
    (
    Name: 'Ella Holiday',
    Place: 'Ella',
    Dates: 'Dec 20, 2026 – Dec 23, 2026',
    Price: 'LKR 35,000',
    ),
    (
    Name: 'Sigiriya Cultural Tour',
    Place: 'Sigiriya',
    Dates: 'Jan 10, 2027 – Jan 12, 2027',
    Price: 'LKR 28,500',
    ),
    (
    Name: 'Mirissa Beach Escape',
    Place: 'Mirissa',
    Dates: 'Feb 04, 2027 – Feb 07, 2027',
    Price: 'LKR 42,000',
    ),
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
              'My Trips',
              style: TextStyle(
                color: Dark_text,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Manage your journeys',
              style: TextStyle(color: Grey_text, fontSize: 13),
            ),
          ],
        ),
        actions: [
          // online badge
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Page_color,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(Icons.cloud_done, color: Link_green, size: 18),
                SizedBox(width: 6),
                Text(
                  'Online',
                  style: TextStyle(color: Link_green, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 18, 17, 90),
        children: [
          const Text(
            'Upcoming Trips',
            style: TextStyle(
              color: Dark_text,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),

          // one card per trip
          for (final Trip in Trips)
            Trip_card(Trip.Name, Trip.Place, Trip.Dates, Trip.Price),
        ],
      ),

      // add button
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Main_green,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add, size: 28),
      ),

      // bottom menu
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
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
          BottomNavigationBarItem(icon: Icon(Icons.work), label: 'My Trips'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Saved',
          ),
        ],
      ),
    );
  }

  // single trip card
  Widget Trip_card(String Name, String Place, String Dates, String Price) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: Colors.white,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Border_color),
      ),
      child: Container(
        // green left edge
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: Link_green, width: 4)),
        ),
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    Name,
                    style: const TextStyle(
                      color: Dark_text,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Page_color,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    Price,
                    style: const TextStyle(
                      color: Main_green,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Info_row(Icons.location_on, Link_green, Place),
            const SizedBox(height: 6),
            Info_row(Icons.calendar_month, Grey_text, Dates),
          ],
        ),
      ),
    );
  }

  // icon with text
  Widget Info_row(IconData Symbol, Color Tint, String Value) {
    return Row(
      children: [
        Icon(Symbol, color: Tint, size: 16),
        const SizedBox(width: 7),
        Text(Value, style: const TextStyle(color: Grey_text, fontSize: 13)),
      ],
    );
  }
}