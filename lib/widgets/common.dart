import 'package:flutter/material.dart';

import '../theme.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// Example: "Sat 14 Nov"
String formatDate(DateTime d) => '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

/// Example: "Sara Ahmed" -> "SA"
String initialsOf(String name) {
  final words = name.trim().split(' ').where((w) => w.isNotEmpty);
  return words.map((w) => w[0].toUpperCase()).take(2).join();
}

/// Opens a new screen.
Future<void> goTo(BuildContext context, Widget page) {
  return Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

const TextStyle errorTextStyle = TextStyle(color: AppColors.error, fontSize: 12.5);

/// White rounded card used across the app.
class InfoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color borderColor;
  final VoidCallback? onTap;

  const InfoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor = AppColors.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: borderColor, width: borderColor == AppColors.border ? 1 : 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Small square showing the day and date, e.g. SAT / 14.
class DateBadge extends StatelessWidget {
  final DateTime date;
  final Color color;

  const DateBadge({super.key, required this.date, this.color = AppColors.sandLight});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 56,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_days[date.weekday - 1].toUpperCase(),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.navy)),
          Text('${date.day}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.navy)),
        ],
      ),
    );
  }
}

/// Small rounded label, e.g. "Joined" or "Pro".
class Pill extends StatelessWidget {
  final String text;
  final Color background;
  final Color color;

  const Pill(this.text, {super.key, this.background = const Color(0xFFE3EEF6), this.color = AppColors.ocean});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
    );
  }
}

/// Green box shown after a form is saved.
class SuccessBox extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SuccessBox({super.key, required this.message, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.successBg, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w600)),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// Circle or rounded square with initials.
class Avatar extends StatelessWidget {
  final String initials;
  final Color color;
  final double size;

  const Avatar(this.initials, {super.key, this.color = AppColors.sand, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size / 3)),
      child: Text(initials,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: size / 2.8, color: AppColors.navy)),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Text(text,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.navy)),
    );
  }
}
