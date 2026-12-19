// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/Trip_controller.dart';
import '../firebase_service.dart';
import '../models.dart';
import 'add_trip_page.dart';
import 'discover_page.dart';
import 'login_page.dart';
import 'saved_page.dart';

class My_trips_page extends StatefulWidget {
  const My_trips_page({super.key});

  @override
  State<My_trips_page> createState() => _My_trips_pageState();
}

// state for the trips list, filters and sync badge
class _My_trips_pageState extends State<My_trips_page> {
  // controller does the database work
  final Trip_controller _Controller = Trip_controller();
  final TextEditingController Search_controller = TextEditingController();

  // trips and screen state
  List<Trip> Trips = [];
  bool Loading = true;
  int Selected_filter = 0;

  // values for the online/offline badge
  bool Is_online = true;
  bool Has_queued_writes = false;
  bool Last_sync_failed = false;
  Timer? _Status_timer;

  // load trips and keep checking the connection
  @override
  void initState() {
    super.initState();
    _Load_trips();
    _Status_timer = Timer.periodic(
      const Duration(seconds: 4),
          (_) => _Update_connection_badge(),
    );
  }

  // check internet and unsynced writes
  Future<void> _Update_connection_badge() async {
    final online = await _Controller.Check_online();
    final pending = await _Controller.Has_pending_sync();
    if (!mounted) return;
    if (online != Is_online || pending != Has_queued_writes) {
      setState(() {
        Is_online = online;
        Has_queued_writes = pending;
        if (online && !pending) {
          Last_sync_failed = false;
        }
      });
    }
  }

  // full load with the spinner
  Future<void> _Load_trips() async {
    setState(() => Loading = true);
    try {
      await _Update_connection_badge();
      // adds sample trips if the list is empty
      await _Controller.Seed_sample_trips();
      final List_items = await _Controller.Load_trips();
      await _Update_connection_badge();
      if (!mounted) return;
      setState(() {
        Trips = List_items;
        Loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => Loading = false);
      _Show_message('Could not load trips.');
    }
  }

  // reload the list without the spinner
  Future<void> _Refresh_trips_silent() async {
    try {
      final List_items = await _Controller.Load_trips();
      await _Update_connection_badge();
      if (!mounted) return;
      setState(() => Trips = List_items);
    } catch (_) {
      if (!mounted) return;
      _Show_message('Could not refresh trips.');
    }
  }

  // snackbar helper
  void _Show_message(String text, {Color? bgColor}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: bgColor,
          behavior: SnackBarBehavior.floating,
          content: Text(text),
        ),
      );
  }

  // message for synced, queued or failed
  void _Apply_write_feedback(
      WriteOutcome outcome, {
        required String syncedMsg,
        required String queuedMsg,
      }) {
    if (outcome.status == SyncStatus.synced) {
      setState(() {
        Is_online = true;
        Last_sync_failed = false;
      });
      _Show_message(syncedMsg, bgColor: Main_green);
    } else if (outcome.status == SyncStatus.queuedOffline) {
      setState(() {
        Is_online = false;
        Has_queued_writes = true;
        Last_sync_failed = false;
      });
      _Show_message(queuedMsg, bgColor: const Color(0xFFB36B00));
    } else {
      setState(() => Last_sync_failed = true);
      _Show_message(
        outcome.errorMessage ?? 'Sync failed. Please check permissions.',
        bgColor: const Color(0xFFB84747),
      );
    }
  }

  // search, filter and sort
  List<Trip> get Filtered_trips {
    final Query = Search_controller.text.trim().toLowerCase();

    return Trips.where((Trip_item) {
      final Completed = _Controller.Is_completed_trip(Trip_item);
      final Matches_filter = Selected_filter == 0 ||
          (Selected_filter == 1 && !Completed) ||
          (Selected_filter == 2 && Completed);
      final Matches_search = Query.isEmpty ||
          Trip_item.title.toLowerCase().contains(Query) ||
          Trip_item.destination.toLowerCase().contains(Query);
      return Matches_filter && Matches_search;
    }).toList()
      ..sort((A, B) {
        final A_date = _Controller.Parse_date(A.startDate);
        final B_date = _Controller.Parse_date(B.startDate);
        return Selected_filter == 2
            ? B_date.compareTo(A_date)
            : A_date.compareTo(B_date);
      });
  }

  // numbers for the summary cards
  int get Upcoming_count => Trips
      .where((Trip_item) => !_Controller.Is_completed_trip(Trip_item))
      .length;

  int get Completed_count =>
      Trips.where((Trip_item) => _Controller.Is_completed_trip(Trip_item)).length;

  // 2026-12-20 to Dec 20, 2026
  String Format_display_date(String Raw_date) {
    final Date = _Controller.Parse_date(Raw_date);
    const Months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${Months[Date.month - 1]} ${Date.day}, ${Date.year}';
  }

  // put commas in the amount
  String Format_budget(int Amount) {
    final Formatted = Amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (Match) => ',',
    );
    return 'LKR $Formatted';
  }

  // date picker in the app green
  Future<DateTime?> Pick_trip_date(
      BuildContext Dialog_ctx,
      DateTime Initial_date, {
        DateTime? First_date,
      }) {
    return showDatePicker(
      context: Dialog_ctx,
      initialDate: Initial_date,
      firstDate: First_date ?? DateTime(2020),
      lastDate: DateTime(2100),
      builder: (Ctx, Child) {
        return Theme(
          data: Theme.of(Ctx).copyWith(
            colorScheme: Theme.of(Ctx).colorScheme.copyWith(
              primary: Main_green,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: Child!,
        );
      },
    );
  }

  // edit dialog, updates the trip
  Future<void> Edit_trip(Trip Trip_item) async {
    final Name_ctrl = TextEditingController(text: Trip_item.title);
    final Place_ctrl = TextEditingController(text: Trip_item.destination);
    final Budget_ctrl = TextEditingController(text: Trip_item.budget.toString());
    final Notes_ctrl = TextEditingController(text: Trip_item.notes);
    final Form_key = GlobalKey<FormState>();

    DateTime Start_date = _Controller.Parse_date(Trip_item.startDate);
    DateTime End_date = _Controller.Parse_date(Trip_item.endDate);
    String? Error_text;
    bool Saving_edit = false;
    WriteOutcome? Edit_outcome;
    String Saved_title = Trip_item.title;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (Dialog_ctx) {
        return StatefulBuilder(
          builder: (Ctx, Set_dialog_state) {
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text(
                'Edit trip details',
                style: TextStyle(
                  color: Dark_text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: Form_key,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Edit_label('Trip name'),
                        TextFormField(
                          controller: Name_ctrl,
                          decoration: _Edit_decoration('e.g. Ella Holiday'),
                          validator: (Val) => (Val == null || Val.trim().isEmpty)
                              ? 'Enter a trip name'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        _Edit_label('Destination'),
                        TextFormField(
                          controller: Place_ctrl,
                          decoration: _Edit_decoration('e.g. Ella'),
                          validator: (Val) => (Val == null || Val.trim().isEmpty)
                              ? 'Enter a destination'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        _Edit_label('Trip dates'),
                        Row(
                          children: [
                            Expanded(
                              child: _Date_picker_field(
                                label: 'Start date',
                                date: Start_date,
                                onTap: () async {
                                  final Picked = await Pick_trip_date(
                                    Dialog_ctx,
                                    Start_date,
                                  );
                                  if (Picked != null) {
                                    Set_dialog_state(() {
                                      Start_date = Picked;
                                      Error_text = End_date.isAfter(Start_date)
                                          ? null
                                          : 'End date must be after start date.';
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _Date_picker_field(
                                label: 'End date',
                                date: End_date,
                                onTap: () async {
                                  final Min_end =
                                  Start_date.add(const Duration(days: 1));
                                  final Picked = await Pick_trip_date(
                                    Dialog_ctx,
                                    End_date.isAfter(Start_date)
                                        ? End_date
                                        : Min_end,
                                    First_date: Start_date,
                                  );
                                  if (Picked != null) {
                                    Set_dialog_state(() {
                                      End_date = Picked;
                                      Error_text = End_date.isAfter(Start_date)
                                          ? null
                                          : 'End date must be after start date.';
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        if (Error_text != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            Error_text!,
                            style: const TextStyle(
                              color: Color(0xFFB84747),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        _Edit_label('Budget (LKR)'),
                        TextFormField(
                          controller: Budget_ctrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: _Edit_decoration('e.g. 35000').copyWith(
                            prefixText: 'LKR ',
                          ),
                          validator: (Val) {
                            final Amount = int.tryParse(Val ?? '') ?? 0;
                            if (Amount <= 0) return 'Enter a budget above 0';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        _Edit_label('Notes'),
                        TextFormField(
                          controller: Notes_ctrl,
                          maxLines: 2,
                          decoration: _Edit_decoration('Optional notes'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: Saving_edit
                      ? null
                      : () => Navigator.of(Dialog_ctx).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Grey_text),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: Saving_edit
                      ? null
                      : () async {
                    // field checks first
                    if (!Form_key.currentState!.validate()) return;

                    // then the date and budget rules
                    final Validation = _Controller.Validate_trip(
                      Title: Name_ctrl.text,
                      Start_date: Start_date,
                      End_date: End_date,
                      Budget_text: Budget_ctrl.text,
                      Allow_past_start: true,
                    );
                    if (Validation != null) {
                      Set_dialog_state(() => Error_text = Validation);
                      return;
                    }

                    Set_dialog_state(() {
                      Saving_edit = true;
                      Error_text = null;
                    });

                    final Trimmed_title = Name_ctrl.text.trim();
                    final Updated = Trip(
                      id: Trip_item.id,
                      title: Trimmed_title,
                      destination: Place_ctrl.text.trim(),
                      startDate: _Controller.Format_date(Start_date),
                      endDate: _Controller.Format_date(End_date),
                      budget: int.parse(Budget_ctrl.text.trim()),
                      notes: Notes_ctrl.text.trim(),
                    );

                    // save the changes
                    final outcome = await _Controller.Update_trip(Updated);
                    if (!Dialog_ctx.mounted) return;

                    if (outcome.isOk) {
                      Edit_outcome = outcome;
                      Saved_title = Trimmed_title;
                      Navigator.of(Dialog_ctx).pop();
                    } else {
                      Set_dialog_state(() {
                        Saving_edit = false;
                        Error_text = outcome.errorMessage ??
                            'Could not update trip in database.';
                      });
                      if (mounted) {
                        setState(() => Last_sync_failed = true);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Main_green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  icon: Saving_edit
                      ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.check, size: 17),
                  label: Text(Saving_edit ? 'Saving...' : 'Save changes'),
                ),
              ],
            );
          },
        );
      },
    );

    if (Edit_outcome != null && mounted) {
      await _Refresh_trips_silent();
      _Apply_write_feedback(
        Edit_outcome!,
        syncedMsg: '$Saved_title updated.',
        queuedMsg: 'Saved offline — will sync when online.',
      );
    }

    // free the controllers after the dialog closes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 400), () {
        Name_ctrl.dispose();
        Place_ctrl.dispose();
        Budget_ctrl.dispose();
        Notes_ctrl.dispose();
      });
    });
  }

  // ask first, then delete
  Future<void> Delete_trip(Trip Trip_item) async {
    final Should_delete = await showDialog<bool>(
      context: context,
      builder: (Dialog_ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete this trip?',
          style: TextStyle(
            color: Dark_text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Remove "${Trip_item.title}" from your saved trips?',
          style: const TextStyle(color: Grey_text, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(Dialog_ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Grey_text)),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(Dialog_ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB84747),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            icon: const Icon(Icons.delete_outline, size: 17),
            label: const Text('Yes, delete'),
          ),
        ],
      ),
    );

    if (Should_delete != true || !mounted) return;

    // delete in the database
    final outcome = await _Controller.Delete_trip(Trip_item.id);
    if (!mounted) return;
    if (outcome.isOk) {
      await _Refresh_trips_silent();
    }
    _Apply_write_feedback(
      outcome,
      syncedMsg: 'Trip deleted.',
      queuedMsg: 'Deleted offline — will sync when online.',
    );
  }

  // open create page, refresh when it comes back
  Future<void> _Open_add_trip() async {
    final Outcome = await Navigator.push<WriteOutcome>(
      context,
      MaterialPageRoute(builder: (_) => const Add_trip_page()),
    );
    if (Outcome != null && mounted) {
      await _Refresh_trips_silent();
      _Apply_write_feedback(
        Outcome,
        syncedMsg: 'Trip saved.',
        queuedMsg: 'Saved offline — will sync when online.',
      );
    }
  }

  // bottom tab switching
  void _Open_tab(int Index) {
    if (Index == 1) return;
    final Target = Index == 0 ? const Discover_page() : const Saved_page();
    final Slide_from = Index == 0 ? const Offset(-1, 0) : const Offset(1, 0);

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => Target,
        transitionsBuilder: (_, Anim, ___, Child) {
          final Offset_anim = Tween<Offset>(
            begin: Slide_from,
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: Anim, curve: Curves.easeOutCubic));
          return SlideTransition(position: Offset_anim, child: Child);
        },
      ),
    );
  }

  // badge: online, offline, queued or failed
  Widget _Connection_badge() {
    String label;
    IconData icon;
    Color fgColor;
    Color bgColor;

    if (Last_sync_failed) {
      label = 'Sync Failed';
      icon = Icons.sync_problem;
      fgColor = const Color(0xFFB84747);
      bgColor = const Color(0xFFFBEAEA);
    } else if (!Is_online && Has_queued_writes) {
      label = 'Offline - Queued';
      icon = Icons.cloud_off;
      fgColor = const Color(0xFFB36B00);
      bgColor = const Color(0xFFFFF4E5);
    } else if (!Is_online) {
      label = 'Offline';
      icon = Icons.cloud_off;
      fgColor = const Color(0xFFB36B00);
      bgColor = const Color(0xFFFFF4E5);
    } else if (Has_queued_writes) {
      label = 'Syncing...';
      icon = Icons.cloud_sync;
      fgColor = Link_green;
      bgColor = Page_color;
    } else {
      label = 'Online';
      icon = Icons.cloud_done;
      fgColor = Link_green;
      bgColor = Page_color;
    }

    return GestureDetector(
      onTap: () async {
        await _Refresh_trips_silent();
        _Show_message(
          Is_online
              ? 'Connected to Firebase cloud.'
              : 'Offline mode: showing cached trips.',
        );
      },
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(icon, color: fgColor, size: 17),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: fgColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // stop the timer and free the search box
  @override
  void dispose() {
    _Status_timer?.cancel();
    Search_controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Visible_trips = Filtered_trips;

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
        actions: [_Connection_badge()],
      ),
      // spinner or the list, pull down to refresh
      body: Loading
          ? const Center(child: CircularProgressIndicator(color: Main_green))
          : RefreshIndicator(
        onRefresh: _Load_trips,
        color: Main_green,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(17, 20, 17, 90),
          children: [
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
                  '${Visible_trips.length} found',
                  style: const TextStyle(color: Grey_text, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 13),
            // empty message or the trip cards
            if (Visible_trips.isEmpty)
              Empty_state(
                searching: Search_controller.text.trim().isNotEmpty,
              )
            else
              for (final Trip_item in Visible_trips) Trip_card(Trip_item),
          ],
        ),
      ),
      // add trip button
      floatingActionButton: FloatingActionButton(
        onPressed: _Open_add_trip,
        backgroundColor: Main_green,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add, size: 28),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: _Open_tab,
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

  // small count card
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

  // one filter tab
  Widget Filter_button(String label, int index) {
    final Selected = Selected_filter == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => Selected_filter = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          decoration: BoxDecoration(
            color: Selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: Selected
                ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Selected ? Main_green : Grey_text,
              fontSize: 12,
              fontWeight: Selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // one trip card
  Widget Trip_card(Trip Trip_item) {
    final Completed = _Controller.Is_completed_trip(Trip_item);
    final Range_text =
        '${Format_display_date(Trip_item.startDate)} – ${Format_display_date(Trip_item.endDate)}';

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
              color: Completed ? const Color(0xFF8A9A91) : Link_green,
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
                    Trip_item.title,
                    style: const TextStyle(
                      color: Dark_text,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: Completed
                        ? const Color(0xFFF0F2F0)
                        : const Color(0xFFE8F3EC),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    Completed ? 'Completed' : 'Upcoming',
                    style: TextStyle(
                      color: Completed ? Grey_text : Main_green,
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
                const Icon(
                  Icons.location_on_outlined,
                  color: Link_green,
                  size: 17,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    Trip_item.destination,
                    style: const TextStyle(color: Grey_text, fontSize: 13),
                  ),
                ),
                Text(
                  Format_budget(Trip_item.budget),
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
                const Icon(
                  Icons.calendar_month_outlined,
                  color: Grey_text,
                  size: 16,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    Range_text,
                    style: const TextStyle(color: Grey_text, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Border_color),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Edit_trip(Trip_item),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Main_green,
                    side: const BorderSide(color: Border_color),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => Delete_trip(Trip_item),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB84747),
                    side: const BorderSide(color: Color(0xFFE9CACA)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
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

  // label above a dialog field
  Widget _Edit_label(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        label,
        style: const TextStyle(
          color: Dark_text,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // dialog field style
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

  // date box inside the dialog
  Widget _Date_picker_field({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    final Formatted = _Controller.Format_date(date);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: InputDecorator(
        decoration: _Edit_decoration(label).copyWith(
          suffixIcon: const Icon(
            Icons.calendar_month_outlined,
            color: Main_green,
            size: 18,
          ),
        ),
        child: Text(
          Formatted,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Dark_text, fontSize: 11.5),
        ),
      ),
    );
  }

  // shown when no trips match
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
            style: const TextStyle(color: Grey_text, fontSize: 12),
          ),
        ],
      ),
    );
  }
}