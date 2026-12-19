// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/Trip_controller.dart';
import 'login_page.dart';

class Add_trip_page extends StatefulWidget {
  const Add_trip_page({super.key});

  // places in the dropdown
  static const Places = [
    'Sigiriya',
    'Ella',
    'Galle Fort',
    'Mirissa',
    'Nuwara Eliya',
    'Kandy',
  ];

  @override
  State<Add_trip_page> createState() => _Add_trip_pageState();
}

class _Add_trip_pageState extends State<Add_trip_page> {
  // controller does validation and saving
  final Trip_controller _Controller = Trip_controller();
  final TextEditingController _Title_ctrl = TextEditingController();
  final TextEditingController _Budget_ctrl = TextEditingController(text: '35000');
  final TextEditingController _Notes_ctrl = TextEditingController();

  // current form values
  String Selected_place = 'Ella';
  late DateTime Start_date;
  late DateTime End_date;
  String? Date_error;
  bool Saving = false;

  // default dates, start in 2 days and end in 5
  @override
  void initState() {
    super.initState();
    final Today = _Controller.Today_date();
    Start_date = Today.add(const Duration(days: 2));
    End_date = Today.add(const Duration(days: 5));
  }

  // free the controllers
  @override
  void dispose() {
    _Title_ctrl.dispose();
    _Budget_ctrl.dispose();
    _Notes_ctrl.dispose();
    super.dispose();
  }

  // start date picker
  Future<void> _Pick_start_date() async {
    final Today = _Controller.Today_date();
    final Picked = await showDatePicker(
      context: context,
      initialDate: Start_date.isBefore(Today) ? Today : Start_date,
      firstDate: Today,
      lastDate: DateTime(Today.year + 3),
    );
    if (Picked == null) return;

    setState(() {
      Start_date = Picked;
      Date_error = End_date.isAfter(Start_date)
          ? null
          : 'End date must be after the start date.';
    });
  }

  // end date picker, must be after start
  Future<void> _Pick_end_date() async {
    final Min_end = Start_date.add(const Duration(days: 1));
    final Picked = await showDatePicker(
      context: context,
      initialDate: End_date.isAfter(Start_date) ? End_date : Min_end,
      firstDate: _Controller.Today_date(),
      lastDate: DateTime(Start_date.year + 3),
    );
    if (Picked == null) return;

    setState(() {
      End_date = Picked;
      Date_error = End_date.isAfter(Start_date)
          ? null
          : 'End date must be after the start date.';
    });
  }

  // snackbar helper
  void _Show_message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // check the inputs then save the trip
  Future<void> _Save_trip() async {
    if (Saving) return;

    final Error_msg = _Controller.Validate_trip(
      Title: _Title_ctrl.text,
      Start_date: Start_date,
      End_date: End_date,
      Budget_text: _Budget_ctrl.text,
    );

    if (Error_msg != null) {
      setState(() => Date_error = Error_msg);
      _Show_message(Error_msg);
      return;
    }

    setState(() {
      Date_error = null;
      Saving = true;
    });

    try {
      // the controller saves it
      await _Controller.Save_trip(
        Title: _Title_ctrl.text,
        Destination_name: Selected_place,
        Start_date: Start_date,
        End_date: End_date,
        Budget: int.parse(_Budget_ctrl.text.trim()),
        Notes: _Notes_ctrl.text,
      );
      if (!mounted) return;
      _Show_message('Trip saved.');
      // back to the trips page
      Navigator.pop(context, true);
    // slow connection
    } on TimeoutException {
      if (!mounted) return;
      setState(() => Date_error = 'Saving timed out. Check connection or rules.');
      _Show_message('Saving timed out. Please try again.');
    // usually means nobody is logged in
    } on StateError catch (err) {
      if (!mounted) return;
      setState(() => Date_error = err.message);
      _Show_message(err.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => Date_error = 'Could not save trip.');
      _Show_message('Could not save trip.');
    } finally {
      if (mounted) setState(() => Saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Page_color,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        centerTitle: true,
        shape: const Border(bottom: BorderSide(color: Border_color)),
        leading: IconButton(
          onPressed: Saving ? null : () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back, color: Dark_text),
        ),
        title: const Text(
          'Create Your Trip',
          style: TextStyle(
            color: Dark_text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // trip title
            TextFormField(
              controller: _Title_ctrl,
              decoration: Box_style('Trip Title', Hint: 'e.g., Ella Holiday'),
            ),
            const SizedBox(height: 16),
            // destination list
            DropdownButtonFormField<String>(
              initialValue: Selected_place,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: Grey_text),
              decoration: Box_style('Destination'),
              items: [
                for (final Place in Add_trip_page.Places)
                  DropdownMenuItem(value: Place, child: Text(Place)),
              ],
              onChanged: (Value) {
                if (Value != null) setState(() => Selected_place = Value);
              },
            ),
            const SizedBox(height: 16),
            // start and end date side by side
            Row(
              children: [
                Expanded(
                  child: Date_box(
                    'Start Date',
                    _Controller.Format_date(Start_date),
                    _Pick_start_date,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Date_box(
                    'End Date',
                    _Controller.Format_date(End_date),
                    _Pick_end_date,
                  ),
                ),
              ],
            ),
            // shows date or save errors
            if (Date_error != null) ...[
              const SizedBox(height: 8),
              Text(
                Date_error!,
                style: const TextStyle(
                  color: Color(0xFFC11F1F),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 16),
            // budget, digits only
            TextFormField(
              controller: _Budget_ctrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: Box_style(
                'Budget (LKR)',
                Start_icon: const Icon(
                  Icons.payments_outlined,
                  color: Grey_text,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // notes
            TextFormField(
              controller: _Notes_ctrl,
              minLines: 4,
              maxLines: 4,
              decoration: Box_style(
                'Travel Notes',
                Hint: 'Visit Nine Arch Bridge...',
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Border_color)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            // save button
            child: FilledButton(
              onPressed: Saving ? null : _Save_trip,
              style: FilledButton.styleFrom(
                backgroundColor: Main_green,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                Saving ? 'Saving...' : 'Save Trip',
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // read only box, tap opens the picker
  Widget Date_box(String Label, String Value, VoidCallback On_tap) {
    return TextFormField(
      key: ValueKey('$Label-$Value'),
      initialValue: Value,
      readOnly: true,
      onTap: On_tap,
      decoration: Box_style(
        Label,
        End_icon: const Icon(Icons.calendar_month, color: Grey_text),
      ),
    );
  }

  // shared box style
  InputDecoration Box_style(
      String Label, {
        String? Hint,
        Widget? Start_icon,
        Widget? End_icon,
      }) {
    final Box_border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFF9AAAA2)),
    );

    return InputDecoration(
      labelText: Label,
      hintText: Hint,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: const TextStyle(color: Grey_text),
      hintStyle: const TextStyle(color: Grey_text),
      prefixIcon: Start_icon,
      suffixIcon: End_icon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      enabledBorder: Box_border,
      focusedBorder: Box_border.copyWith(
        borderSide: const BorderSide(color: Main_green, width: 1.5),
      ),
    );
  }
}