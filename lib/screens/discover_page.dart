// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_provider.dart';
import '../models.dart';
import 'destination_page.dart';
import 'login_page.dart';
import 'my_trips_page.dart';
import 'saved_page.dart';

class Discover_page extends StatefulWidget {
  const Discover_page({super.key});

  @override
  State<Discover_page> createState() => _Discover_pageState();
}

// state for the explore page
class _Discover_pageState extends State<Discover_page> {
  // load places after the first frame
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<App_provider>().Sync_destinations();
    });
  }

  // ask before closing the app
  Future<void> Confirm_exit() async {
    final Exit = await showDialog<bool>(
      context: context,
      builder: (Ctx) => AlertDialog(
        title: const Text('Exit app?'),
        content: const Text('Do you want to close LankaTrail?'),
        // profile icon logs out
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(Ctx, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(Ctx, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (Exit == true) {
      SystemNavigator.pop();
    }
  }

  // ask first, then sign out and go to login
  Future<void> Confirm_logout() async {
    final Provider_ref = context.read<App_provider>();
    final Leave = await showDialog<bool>(
      context: context,
      builder: (Ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Sign out of your LankaTrail account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(Ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(Ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (Leave == true && mounted) {
      await Provider_ref.Logout();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Login_page()),
      );
    }
  }

  // switch bottom tabs with a slide
  void Open_tab(int Index) {
    if (Index == 0) return;
    final Target = Index == 1 ? const My_trips_page() : const Saved_page();
    final Slide_from = Index > 0 ? const Offset(1, 0) : const Offset(-1, 0);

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

  // open details of the tapped place
  void Open_destination(Destination Place) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Destination_page(
          Name: Place.name,
          Tag: Place.category,
          Photo: Place.imageAsset,
          Province: Place.province,
          Best_time: Place.bestTime,
          About: Place.description,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // rebuilds when places or search change
    final State_data = context.watch<App_provider>();
    // places left after the search filter
    final List_places = State_data.Filtered_destinations;

    // back button asks to exit
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (Did_pop, _) {
        if (!Did_pop) Confirm_exit();
      },
      child: Scaffold(
        backgroundColor: Page_color,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          centerTitle: false,
          titleSpacing: 0,
          shape: const Border(bottom: BorderSide(color: Border_color)),
          leading: IconButton(
            onPressed: Confirm_exit,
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
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: IconButton(
                onPressed: Confirm_logout,
                style: IconButton.styleFrom(backgroundColor: Page_color),
                icon: const Icon(Icons.person_outline, color: Main_green),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(25, 28, 25, 20),
          children: [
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
              onChanged: State_data.Set_query,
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
            // 2 column place grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: List_places.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 122,
              ),
              itemBuilder: (Context, Index) => Place_card(List_places[Index]),
            ),
          ],
        ),
        // bottom menu
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 0,
          onTap: Open_tab,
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
      ),
    );
  }

  // one place card
  Widget Place_card(Destination Place) {
    return InkWell(
      onTap: () => Open_destination(Place),
      borderRadius: BorderRadius.circular(8),
      child: Card(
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
                'assets/images/${Place.imageAsset}',
                fit: BoxFit.cover,
                errorBuilder: (Context, Error, Stack) =>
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
                        Place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Dark_text,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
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
                            Place.category,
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
      ),
    );
  }
}