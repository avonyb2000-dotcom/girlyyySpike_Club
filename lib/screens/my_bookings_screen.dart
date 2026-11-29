import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  Future<void> _confirmCancel(Booking booking) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: Text('${booking.courtType} court on ${formatDate(booking.date)} at ${booking.slot}. '
            "This can't be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep it')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, cancel'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await DBHelper.cancelBooking(booking.id);
      await AppData.loadAll();
      if (mounted) setState(() {});
    }
  }

  Widget _card(Booking b, {required bool past}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Opacity(
        opacity: past ? 0.7 : 1,
        child: InfoCard(
          child: Column(
            children: [
              Row(
                children: [
                  DateBadge(date: b.date),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${b.courtType} court', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('${b.slot} · ${b.players} players',
                            style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                      ],
                    ),
                  ),
                  if (past)
                    const Pill('Completed', background: Color(0xFFF2ECE0), color: AppColors.muted)
                  else if (b.cancelled)
                    const Pill('Cancelled', background: Color(0xFFFFE5E1), color: Color(0xFFA3261B))
                  else
                    const Pill('Confirmed', background: AppColors.successBg, color: AppColors.success),
                ],
              ),
              if (!past && !b.cancelled) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFA3261B),
                      side: const BorderSide(color: Color(0xFFE2B4AE)),
                    ),
                    onPressed: () => _confirmCancel(b),
                    child: const Text('Cancel booking'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = AppData.today();
    final upcoming = AppData.bookings.where((b) => !b.date.isBefore(today)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final past = AppData.bookings.where((b) => b.date.isBefore(today)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionTitle('Upcoming'),
          if (upcoming.isEmpty) const Text('No upcoming bookings.', style: TextStyle(color: AppColors.muted)),
          for (final b in upcoming) _card(b, past: false),
          const SectionTitle('Past'),
          for (final b in past) _card(b, past: true),
        ],
      ),
    );
  }
}
