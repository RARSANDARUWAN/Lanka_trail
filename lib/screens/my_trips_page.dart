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

  String Format_budget(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 'LKR 0';
    final amount = int.tryParse(digits) ?? 0;
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    return 'LKR $formatted';
  }

  Future<DateTime?> Pick_trip_date(
    BuildContext dialogContext,
    DateTime initialDate, {
    DateTime? firstDate,
  }) {
    return showDatePicker(
      context: dialogContext,
      initialDate: initialDate,
      firstDate: firstDate ?? DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Main_green,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
  }

  Future<void> Edit_trip(Map<String, dynamic> trip) async {
    final nameController = TextEditingController(text: trip['Name'].toString());
    final placeController = TextEditingController(text: trip['Place'].toString());
    final budgetController = TextEditingController(
      text: trip['Price'].toString().replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final formKey = GlobalKey<FormState>();
    DateTime startDate = trip['StartDate'] as DateTime;
    DateTime endDate = trip['EndDate'] as DateTime;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Page_color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.edit_outlined,
                        color: Main_green, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Edit trip details',
                      style: TextStyle(
                        color: Dark_text,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        _Edit_label('Trip name'),
                        TextFormField(
                          controller: nameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: _Edit_decoration('e.g. Ella Holiday'),
                          validator: (value) => value == null || value.trim().isEmpty
                              ? 'Please enter a trip name'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        _Edit_label('Destination'),
                        TextFormField(
                          controller: placeController,
                          textCapitalization: TextCapitalization.words,
                          decoration: _Edit_decoration('e.g. Ella'),
                          validator: (value) => value == null || value.trim().isEmpty
                              ? 'Please enter a destination'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        _Edit_label('Trip dates'),
                        Row(
                          children: [
                            Expanded(
                              child: _Date_picker_field(
                                label: 'Start date',
                                date: startDate,
                                onTap: () async {
                                  final picked = await Pick_trip_date(
                                    dialogContext,
                                    startDate,
                                  );
                                  if (picked != null) {
                                    setDialogState(() {
                                      startDate = picked;
                                      if (endDate.isBefore(startDate)) {
                                        endDate = startDate;
                                      }
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _Date_picker_field(
                                label: 'End date',
                                date: endDate,
                                onTap: () async {
                                  final picked = await Pick_trip_date(
                                    dialogContext,
                                    endDate.isBefore(startDate) ? startDate : endDate,
                                    firstDate: startDate,
                                  );
                                  if (picked != null) {
                                    setDialogState(() => endDate = picked);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap a date field to open the calendar.',
                          style: TextStyle(color: Grey_text, fontSize: 11),
                        ),
                        const SizedBox(height: 14),
                        _Edit_label('Estimated budget (LKR)'),
                        TextFormField(
                          controller: budgetController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: _Edit_decoration('e.g. 35000').copyWith(
                            prefixText: 'LKR ',
                          ),
                          validator: (value) {
                            final amount = int.tryParse(value ?? '');
                            if (amount == null || amount < 0) {
                              return 'Enter a valid budget';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Grey_text, fontWeight: FontWeight.w600),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    if (endDate.isBefore(startDate)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('End date cannot be before start date.'),
                        ),
                      );
                      return;
                    }
                    setState(() {
                      trip['Name'] = nameController.text.trim();
                      trip['Place'] = placeController.text.trim();
                      trip['StartDate'] = startDate;
                      trip['EndDate'] = endDate;
                      trip['Price'] = Format_budget(budgetController.text);
                    });
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(content: Text('Trip details updated.')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Main_green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                  ),
                  icon: const Icon(Icons.check, size: 17),
                  label: const Text('Save changes'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    placeController.dispose();
    budgetController.dispose();
  }

  Future<void> Delete_trip(Map<String, dynamic> trip) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        title: const Text(
          'Delete this trip?',
          style: TextStyle(
            color: Dark_text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to remove "${trip['Name']}"? This action cannot be undone.',
          style: const TextStyle(color: Grey_text, fontSize: 13, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Grey_text, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB84747),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
            ),
            icon: const Icon(Icons.delete_outline, size: 17),
            label: const Text('Yes, delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      setState(() => Trips.remove(trip));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip deleted.')),
      );
    }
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
            Text('My Trips', style: TextStyle(
              color: Dark_text, fontSize: 21, fontWeight: FontWeight.w700,
            )),
            Text('Manage your journeys',
                style: TextStyle(color: Grey_text, fontSize: 13)),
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
            child: const Row(children: [
              Icon(Icons.cloud_done, color: Link_green, size: 17),
              SizedBox(width: 5),
              Text('Online', style: TextStyle(
                color: Link_green, fontSize: 12, fontWeight: FontWeight.w600,
              )),
            ]),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(17, 20, 17, 24),
              children: [
                Row(children: [
                  const Expanded(child: Text('Your journeys', style: TextStyle(
                    color: Dark_text, fontSize: 18, fontWeight: FontWeight.w700,
                  ))),
                  Text('${Trips.length} trips', style: const TextStyle(
                    color: Grey_text, fontSize: 12, fontWeight: FontWeight.w500,
                  )),
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: Summary_card(
                    icon: Icons.luggage_outlined,
                    title: 'Upcoming',
                    count: Upcoming_count,
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: Summary_card(
                    icon: Icons.check_circle_outline,
                    title: 'Completed',
                    count: Completed_count,
                  )),
                ]),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Border_color),
                  ),
                  child: TextField(
                    controller: Search_controller,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Dark_text, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search Ella, Sigiriya, Mirissa...',
                      hintStyle: const TextStyle(color: Grey_text, fontSize: 13),
                      prefixIcon: const Icon(Icons.search, color: Grey_text, size: 21),
                      suffixIcon: Search_controller.text.isEmpty ? null : IconButton(
                        onPressed: () {
                          Search_controller.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close, color: Grey_text, size: 19),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECEFEA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    Filter_button('All', 0),
                    Filter_button('Upcoming', 1),
                    Filter_button('Completed', 2),
                  ]),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: Text(
                    Selected_filter == 1
                        ? 'Upcoming Trips'
                        : Selected_filter == 2 ? 'Completed Trips' : 'All Trips',
                    style: const TextStyle(
                      color: Dark_text, fontSize: 16, fontWeight: FontWeight.w700,
                    ),
                  )),
                  Text('${visibleTrips.length} found',
                      style: const TextStyle(color: Grey_text, fontSize: 12)),
                ]),
                const SizedBox(height: 13),
                if (visibleTrips.isEmpty)
                  Empty_state(searching: Search_controller.text.trim().isNotEmpty)
                else
                  for (final trip in visibleTrips) Trip_card(trip),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Connect this button to your Add Trip page.')),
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
          BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.work_outline), label: 'My Trips'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Saved'),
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
      child: Row(children: [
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
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$count', style: const TextStyle(
              color: Dark_text, fontSize: 17, fontWeight: FontWeight.w700,
            )),
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Grey_text, fontSize: 11)),
          ],
        )),
      ]),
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
            boxShadow: selected ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ] : [],
          ),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(
            color: selected ? Main_green : Grey_text,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          )),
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
        decoration: BoxDecoration(border: Border(
          left: BorderSide(
            color: completed ? const Color(0xFF8A9A91) : Link_green,
            width: 4,
          ),
        )),
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(trip['Name'].toString(), style: const TextStyle(
                color: Dark_text, fontSize: 14.5, fontWeight: FontWeight.w700,
              ))),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: completed ? const Color(0xFFF0F2F0) : const Color(0xFFE8F3EC),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(completed ? 'Completed' : 'Upcoming', style: TextStyle(
                  color: completed ? Grey_text : Main_green,
                  fontSize: 10.5, fontWeight: FontWeight.w700,
                )),
              ),
            ]),
            const SizedBox(height: 9),
            Row(children: [
              const Icon(Icons.location_on_outlined, color: Link_green, size: 17),
              const SizedBox(width: 6),
              Expanded(child: Text(trip['Place'].toString(), style: const TextStyle(
                color: Grey_text, fontSize: 13,
              ))),
              Text(trip['Price'].toString(), style: const TextStyle(
                color: Main_green, fontSize: 12.5, fontWeight: FontWeight.w700,
              )),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.calendar_month_outlined, color: Grey_text, size: 16),
              const SizedBox(width: 7),
              Expanded(child: Text(Date_range(trip), style: const TextStyle(
                color: Grey_text, fontSize: 12,
              ))),
            ]),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Border_color),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Edit_trip(trip),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Main_green,
                    side: const BorderSide(color: Border_color),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => Delete_trip(trip),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB84747),
                    side: const BorderSide(color: Color(0xFFE9CACA)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _Edit_label(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(label, style: const TextStyle(
        color: Dark_text, fontSize: 12.5, fontWeight: FontWeight.w700,
      )),
    );
  }

  InputDecoration _Edit_decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Grey_text, fontSize: 12),
      filled: true,
      fillColor: const Color(0xFFFAFBFA),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Border_color),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Border_color),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Main_green, width: 1.3),
      ),
      errorStyle: const TextStyle(fontSize: 10.5),
    );
  }

  Widget _Date_picker_field({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: InputDecorator(
        decoration: _Edit_decoration(label).copyWith(
          suffixIcon: const Icon(Icons.calendar_month_outlined,
              color: Main_green, size: 18),
        ),
        child: Text(
          Format_date(date),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Dark_text, fontSize: 11.5),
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
      child: Column(children: [
        Icon(searching ? Icons.search_off : Icons.luggage_outlined,
            color: Link_green, size: 38),
        const SizedBox(height: 12),
        Text(searching ? 'No trips found' : 'No trips in this section',
            style: const TextStyle(
              color: Dark_text, fontSize: 15, fontWeight: FontWeight.w700,
            )),
        const SizedBox(height: 5),
        Text(
          searching
              ? 'Try another destination or trip name.'
              : 'Your trips will appear here when you add them.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Grey_text, fontSize: 12),
        ),
      ]),
    );
  }
}
