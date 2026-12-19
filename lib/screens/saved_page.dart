// ignore_for_file: non_constant_identifier_names, camel_case_types, constant_identifier_names, unnecessary_underscores, avoid_types_as_parameter_names

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../firebase_service.dart';
import 'discover_page.dart';
import 'login_page.dart';
import 'my_trips_page.dart';

const Heart_color = Color(0xFFE0AC66);

class Saved_page extends StatefulWidget {
  const Saved_page({super.key});

  @override
  State<Saved_page> createState() => _Saved_pageState();
}

// state for the saved places list
class _Saved_pageState extends State<Saved_page> {
  // give up after 8 seconds
  static const Duration _loadTimeout = Duration(seconds: 8);

  final FirebaseService _Service = FirebaseService();
  // saved list and loading flag
  List<dynamic> Saved_places = [];
  bool Is_loading = true;

  // load the list when the page opens
  @override
  void initState() {
    super.initState();
    _Load_places();
  }

  // get saved places from firestore
  Future<void> _Load_places() async {
    setState(() => Is_loading = true);
    try {
      final Items = await _Service.loadSavedPlaces().timeout(_loadTimeout);
      if (!mounted) return;
      setState(() {
        Saved_places = Items is List ? List<dynamic>.from(Items) : [];
        Is_loading = false;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() => Is_loading = false);
      _Show_message('Connection timed out while loading saved places.');
    } catch (_) {
      if (!mounted) return;
      setState(() => Is_loading = false);
      _Show_message('Could not load saved places.');
    }
  }

  // un-save a place
  Future<void> _Delete_place(String Place_id, String Name) async {
    try {
      await _Service.removeSavedPlace(Place_id).timeout(_loadTimeout);
      if (!mounted) return;
      setState(() {
        Saved_places.removeWhere((Item) {
          if (Item is! Map) return false;
          final Id = (Item['id'] ?? Item['destinationId'] ?? '').toString();
          return Id == Place_id;
        });
      });
      _Show_message('$Name removed from saved');
    } on TimeoutException {
      _Show_message('Connection timed out while removing place.');
    } catch (_) {
      _Show_message('Could not remove place');
    }
  }

  // snackbar helper
  void _Show_message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // bottom tabs
  void _Open_tab(int Index) {
    if (Index == 2) return;
    final Target = Index == 0 ? const Discover_page() : const My_trips_page();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => Target,
        transitionsBuilder: (_, Anim, ___, Child) {
          final Offset_anim = Tween<Offset>(
            begin: const Offset(-1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: Anim, curve: Curves.easeOutCubic));
          return SlideTransition(position: Offset_anim, child: Child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Page_color,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        toolbarHeight: 70,
        centerTitle: false,
        titleSpacing: 0,
        shape: const Border(bottom: BorderSide(color: Border_color)),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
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
      // spinner, empty text or the list
      body: Is_loading
          ? const Center(child: CircularProgressIndicator(color: Main_green))
          : Saved_places.isEmpty
          ? const Center(
        child: Text(
          'No saved places yet.',
          style: TextStyle(color: Grey_text, fontSize: 15),
        ),
      )
          : RefreshIndicator(
        // pull down to reload
        onRefresh: _Load_places,
        color: Main_green,
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: Saved_places.length,
          itemBuilder: (_, Index) => _Saved_card(Saved_places[Index]),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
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
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Saved'),
        ],
      ),
    );
  }

  // one saved place row
  Widget _Saved_card(dynamic Raw_place) {
    // data can be empty so use defaults
    final Place = Raw_place is Map ? Raw_place : <dynamic, dynamic>{};
    final Id = (Place['id'] ?? Place['destinationId'] ?? '').toString();
    final Name = (Place['name'] ?? '').toString();
    final Province = (Place['province'] ?? '').toString();
    final Photo = (Place['imageAsset'] ?? 'sigiriya.jpg').toString();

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
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/$Photo',
                width: 62,
                height: 62,
                fit: BoxFit.cover,
                errorBuilder: (_, Err, __) => const SizedBox(
                  width: 62,
                  height: 62,
                  child: Icon(Icons.image_outlined, color: Grey_text),
                ),
              ),
            ),
            const SizedBox(width: 14),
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
            // heart removes it from saved
            IconButton(
              onPressed: () => _Delete_place(Id, Name),
              icon: const Icon(Icons.favorite, color: Heart_color, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}