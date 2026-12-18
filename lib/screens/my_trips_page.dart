// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Reuses the same colours as the login page.
import 'login_page.dart';

class My_trips_page extends StatefulWidget {
  const My_trips_page({super.key});

  @override
  State<My_trips_page> createState() => _My_trips_pageState();
}

class _My_trips_pageState extends State<My_trips_page> {
  final TextEditingController Search_controller = TextEditingController();

  final List<Map<String, dynamic>> Trips = [
    {
      'Name': 'Ella Holiday',
      'Place': 'Ella',
      'StartDate': DateTime(2026, 12, 20),
      'EndDate': DateTime(2026, 12, 23),
      'Price': 'LKR 35,000',
    },
    {
      'Name': 'Sigiriya Cultural Tour',
      'Place': 'Sigiriya',
      'StartDate': DateTime(2027, 1, 10),
      'EndDate': DateTime(2027, 1, 12),
      'Price': 'LKR 28,500',
    },
    {
      'Name': 'Mirissa Beach Escape',
      'Place': 'Mirissa',
      'StartDate': DateTime(2027, 2, 4),
      'EndDate': DateTime(2027, 2, 7),
      'Price': 'LKR 42,000',
    },
    {
      'Name': 'Kandy City Visit',
      'Place': 'Kandy',
      'StartDate': DateTime(2026, 11, 15),
      'EndDate': DateTime(2026, 11, 17),
      'Price': 'LKR 18,000',
    },
    {
      'Name': 'Galle Fort Weekend',
      'Place': 'Galle',
      'StartDate': DateTime(2026, 10, 5),
      'EndDate': DateTime(2026, 10, 7),
      'Price': 'LKR 22,500',
    },
  ];

  // 0 = All, 1 = Upcoming, 2 = Completed
  int Selected_filter = 0;

  DateTime get Today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool Is_completed(Map<String, dynamic> trip) {
    final endDate = trip['EndDate'] as DateTime;
    return endDate.isBefore(Today);
  }

  List<Map<String, dynamic>> get Filtered_trips {
    final query = Search_controller.text.trim().toLowerCase();

    return Trips.where((trip) {
      final completed = Is_completed(trip);

      final matchesFilter = Selected_filter == 0 ||
          (Selected_filter == 1 && !completed) ||
          (Selected_filter == 2 && completed);

      final matchesSearch = query.isEmpty ||
          trip['Name'].toString().toLowerCase().contains(query) ||
          trip['Place'].toString().toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList()
      ..sort((a, b) {
        final aDate = a['StartDate'] as DateTime;
        final bDate = b['StartDate'] as DateTime;
        return Selected_filter == 2
            ? bDate.compareTo(aDate)
            : aDate.compareTo(bDate);
      });
  }

  int get Upcoming_count =>
      Trips.where((trip) => !Is_completed(trip)).length;

  int get Completed_count =>
      Trips.where((trip) => Is_completed(trip)).length;

  String Format_date(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String Date_range(Map<String, dynamic> trip) {
    final start = trip['StartDate'] as DateTime;
    final end = trip['EndDate'] as DateTime;
    return '${Format_date(start)} – ${Format_date(end)}';
  }

  @override
  void dispose() {
    Search_controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleTrips = Filtered_trips;

    return Scaffold(
      backgroundColor: Page_color,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        toolbarHeight: 70,
        centerTitle: false,
        titleSpacing: 20,
        automaticallyImplyLeading: false,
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
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Page_color,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(Icons.cloud_done, color: Link_green, size: 17),
                SizedBox(width: 5),
                Text(
                  'Online',
                  style: TextStyle(
                    color: Link_green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(17, 20, 17, 24),
              children: [
                // Summary heading and trip counts.
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your journeys',
                        style: TextStyle(
                          color: Dark_text,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${Trips.length} trips',
                      style: const TextStyle(
                        color: Grey_text,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: Summary_card(
                        icon: Icons.luggage_outlined,
                        title: 'Upcoming',
                        count: Upcoming_count,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Summary_card(
                        icon: Icons.check_circle_outline,
                        title: 'Completed',
                        count: Completed_count,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Search by destination or trip name.
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Border_color),
                  ),
                  child: TextField(
                    controller: Search_controller,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      color: Dark_text,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search Ella, Sigiriya, Mirissa...',
                      hintStyle: const TextStyle(
                        color: Grey_text,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Grey_text,
                        size: 21,
                      ),
                      suffixIcon: Search_controller.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                Search_controller.clear();
                                setState(() {});
                              },
                              icon: const Icon(
                                Icons.close,
                                color: Grey_text,
                                size: 19,
                              ),
                            ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // All / Upcoming / Completed filter buttons.
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECEFEA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Filter_button('All', 0),
                      Filter_button('Upcoming', 1),
                      Filter_button('Completed', 2),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Selected_filter == 1
                            ? 'Upcoming Trips'
                            : Selected_filter == 2
                                ? 'Completed Trips'
                                : 'All Trips',
                        style: const TextStyle(
                          color: Dark_text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${visibleTrips.length} found',
                      style: const TextStyle(
                        color: Grey_text,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),

                if (visibleTrips.isEmpty)
                  Empty_state(
                    searching: Search_controller.text.trim().isNotEmpty,
                  )
                else
                  for (final trip in visibleTrips)
                    Trip_card(trip),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Connect this button to your Add Trip page.'),
            ),
          );
        },
        backgroundColor: Main_green,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add, size: 28),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: (index) {
          // Connect these destinations to your existing navigation routes.
        },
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
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Saved',
          ),
        ],
      ),
    );
  }

  Widget Summary_card({
    required IconData icon,
    required String title,
    required int count,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Border_color),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Page_color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Main_green, size: 19),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Dark_text,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Grey_text, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget Filter_button(String label, int index) {
    final selected = Selected_filter == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => Selected_filter = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    )
                  ]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Main_green : Grey_text,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget Trip_card(Map<String, dynamic> trip) {
    final completed = Is_completed(trip);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Border_color),
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: completed ? const Color(0xFF8A9A91) : Link_green,
              width: 4,
            ),
          ),
        ),
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    trip['Name'].toString(),
                    style: const TextStyle(
                      color: Dark_text,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: completed
                        ? const Color(0xFFF0F2F0)
                        : const Color(0xFFE8F3EC),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    completed ? 'Completed' : 'Upcoming',
                    style: TextStyle(
                      color: completed ? Grey_text : Main_green,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    color: Link_green, size: 17),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    trip['Place'].toString(),
                    style: const TextStyle(
                      color: Grey_text,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  trip['Price'].toString(),
                  style: const TextStyle(
                    color: Main_green,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_month_outlined,
                    color: Grey_text, size: 16),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    Date_range(trip),
                    style: const TextStyle(
                      color: Grey_text,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget Empty_state({required bool searching}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Border_color),
      ),
      child: Column(
        children: [
          Icon(
            searching ? Icons.search_off : Icons.luggage_outlined,
            color: Link_green,
            size: 38,
          ),
          const SizedBox(height: 12),
          Text(
            searching ? 'No trips found' : 'No trips in this section',
            style: const TextStyle(
              color: Dark_text,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            searching
                ? 'Try another destination or trip name.'
                : 'Your trips will appear here when you add them.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Grey_text,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
