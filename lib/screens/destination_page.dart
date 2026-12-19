// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/Destination_controller.dart';
import '../models.dart';
import 'add_trip_page.dart';
import 'login_page.dart';

const Gold_color = Color(0xFFDDA85C);
const Cream_color = Color(0xFFFBF1E4);
const Save_red = Color(0xFFD62828);

class Destination_page extends StatefulWidget {
  final String Name;
  final String Tag;
  final String Photo;
  final String Province;
  final String Best_time;
  final String About;
  final String? Place_id;

  const Destination_page({
    super.key,
    required this.Name,
    required this.Tag,
    required this.Photo,
    required this.Province,
    required this.Best_time,
    required this.About,
    this.Place_id,
  });

  @override
  State<Destination_page> createState() => _Destination_pageState();
}

// state for the heart and its animation
class _Destination_pageState extends State<Destination_page>
    with SingleTickerProviderStateMixin {
  // handles save and unsave
  final Destination_controller _Controller = Destination_controller();
  // little bounce for the heart
  late final AnimationController _Jump_ctrl;
  late final Animation<double> _Jump_anim;

  // saved flag, busy flag stops double taps
  bool Is_saved = false;
  bool Busy = false;

  // make an id like galle_fort from the name
  String get _Id {
    final Raw = (widget.Place_id ?? widget.Name).trim().toLowerCase();
    return Raw.replaceAll(' ', '_');
  }

  // model object that gets saved
  Destination get _Place => Destination(
    id: _Id,
    name: widget.Name,
    province: widget.Province,
    category: widget.Tag,
    bestTime: widget.Best_time,
    description: widget.About,
    imageAsset: widget.Photo,
  );

  // set up the animation and check if already saved
  @override
  void initState() {
    super.initState();
    _Jump_ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _Jump_anim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _Jump_ctrl, curve: Curves.easeOut));

    _Load_saved_state();
  }

  // ask firestore if this place is saved
  Future<void> _Load_saved_state() async {
    final Saved = await _Controller.Is_saved(_Id);
    if (mounted) setState(() => Is_saved = Saved);
  }

  // save or unsave, heart changes first
  Future<void> _Handle_toggle_save() async {
    if (Busy) return;
    setState(() => Busy = true);

    // update the heart straight away
    final Next_saved = !Is_saved;
    setState(() => Is_saved = Next_saved);
    _Jump_ctrl.forward(from: 0);

    try {
      // then update the database
      final Saved_now = await _Controller.Toggle_saved(_Place, !Next_saved);
      if (!mounted) return;
      setState(() => Is_saved = Saved_now);

      final Label = widget.Name.toUpperCase();
      final Msg = Saved_now ? '$Label is saved' : '$Label removed from saved';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(Msg)));
    } catch (_) {
      if (!mounted) return;
      // offline, so it is kept on the phone
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${widget.Name.toUpperCase()} saved locally')),
        );
    } finally {
      if (mounted) setState(() => Busy = false);
    }
  }

  // open the create trip page
  void _Open_plan_trip() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Add_trip_page()),
    );
  }

  // stop the animation
  @override
  void dispose() {
    _Jump_ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // photo takes 44% of the screen
    final Photo_height = MediaQuery.sizeOf(context).height * 0.44;
    // red when saved, gold when not
    final Heart_tint = Is_saved ? Save_red : Gold_color;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // scroll area with photo and details
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: Photo_height,
                    child: Image.asset(
                      'assets/images/${widget.Photo}',
                      fit: BoxFit.cover,
                      errorBuilder: (Context, Error, Stack) => const ColoredBox(
                        color: Main_green,
                        child: Icon(Icons.image_outlined, color: Colors.white, size: 42),
                      ),
                    ),
                  ),
                  // pull the white sheet up over the photo
                  Transform.translate(
                    offset: const Offset(0, -20),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      padding: const EdgeInsets.fromLTRB(25, 24, 25, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.Name.isEmpty ? 'Destination' : widget.Name,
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
                                  widget.Tag.isEmpty ? 'Explore' : widget.Tag,
                                  style: const TextStyle(color: Main_green),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Link_green, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  widget.Province.isEmpty ? 'Sri Lanka' : widget.Province,
                                  style: const TextStyle(color: Grey_text),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Info_pill(
                            Cream_color,
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_month, color: Gold_color, size: 16),
                                const SizedBox(width: 7),
                                Text(
                                  'Best time: ${widget.Best_time.isEmpty ? 'All year' : widget.Best_time}',
                                  style: const TextStyle(color: Dark_text),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            widget.About.isEmpty
                                ? 'Details will appear here once loaded.'
                                : widget.About,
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
                ],
              ),
            ),

            // back, title and heart on top of the photo
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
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
                      // heart bounces when tapped
                      ScaleTransition(
                        scale: _Jump_anim,
                        child: Round_button(
                          Is_saved ? Icons.favorite : Icons.favorite_border,
                          Heart_tint,
                          _Handle_toggle_save,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        // save and plan trip buttons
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
                      onPressed: _Handle_toggle_save,
                      icon: Icon(
                        Is_saved ? Icons.favorite : Icons.favorite_border,
                        color: Is_saved ? Colors.white : Main_green,
                      ),
                      label: Text(Is_saved ? 'Saved' : 'Save'),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Is_saved ? Save_red : Colors.white,
                        foregroundColor: Is_saved ? Colors.white : Main_green,
                        side: BorderSide(color: Is_saved ? Save_red : Main_green),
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
                      onPressed: _Open_plan_trip,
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

  // white round button
  Widget Round_button(IconData Symbol, Color Tint, VoidCallback On_tap) {
    return IconButton(
      onPressed: On_tap,
      style: IconButton.styleFrom(backgroundColor: Colors.white),
      icon: Icon(Symbol, color: Tint),
    );
  }
}