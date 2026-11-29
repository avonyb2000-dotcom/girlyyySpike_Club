import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';
import 'my_bookings_screen.dart';

class BookCourtScreen extends StatefulWidget {
  const BookCourtScreen({super.key});

  @override
  State<BookCourtScreen> createState() => _BookCourtScreenState();
}

class _BookCourtScreenState extends State<BookCourtScreen> {
  final _formKey = GlobalKey<FormState>();
  final _players = TextEditingController();
  String? _court;
  DateTime? _date;
  String? _slot;
  String? _confirmation;

  @override
  void dispose() {
    _players.dispose();
    super.dispose();
  }

  Future<void> _book() async {
    setState(() => _confirmation = null);
    if (!_formKey.currentState!.validate()) return;
    final playerId = AppData.currentPlayerId;
    if (playerId == null) return;
    await DBHelper.insertBooking(playerId, _court!, _date!, _slot!, int.parse(_players.text.trim()));
    await AppData.loadAll();
    if (!mounted) return;
    setState(() {
      _confirmation = 'Booked: $_court court · ${formatDate(_date!)} · $_slot';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a court'),
        actions: [
          IconButton(
            tooltip: 'My bookings',
            icon: const Icon(Icons.bookmark),
            onPressed: () => goTo(context, const MyBookingsScreen()),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceField(
                label: 'Court type',
                options: const ['Indoor', 'Beach'],
                validator: (v) => v == null ? 'Please choose a court type' : null,
                onChanged: (v) => _court = v,
              ),
              const SizedBox(height: 18),
              DateField(
                label: 'Date',
                validator: Validators.notPast,
                onChanged: (d) => _date = d,
              ),
              const SizedBox(height: 18),
              ChoiceField(
                label: 'Time slot',
                options: AppData.timeSlots,
                disabledOptions: AppData.takenSlots,
                validator: (v) => v == null ? 'Please choose a time slot' : null,
                onChanged: (v) => _slot = v,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _players,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Number of players', hintText: '1-12'),
                validator: (v) => Validators.intRange(v, 'Number of players', 1, 12),
              ),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _book, child: const Text('Confirm booking')),
              if (_confirmation != null) ...[
                const SizedBox(height: 16),
                SuccessBox(
                  message: _confirmation!,
                  actionLabel: 'View',
                  onAction: () => goTo(context, const MyBookingsScreen()),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
