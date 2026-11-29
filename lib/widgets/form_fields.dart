import 'package:flutter/material.dart';

import '../theme.dart';
import 'common.dart';

/// A row of choice chips that works inside a Form, so it can be validated.
class ChoiceField extends FormField<String> {
  ChoiceField({
    super.key,
    required String label,
    required List<String> options,
    super.initialValue,
    super.validator,
    ValueChanged<String>? onChanged,
    List<String> disabledOptions = const [],
  }) : super(
          builder: (state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: options.map((option) {
                    final disabled = disabledOptions.contains(option);
                    return ChoiceChip(
                      label: Text(disabled ? '$option · full' : option),
                      selected: state.value == option,
                      selectedColor: AppColors.sand,
                      backgroundColor: Colors.white,
                      side: BorderSide(color: state.hasError ? AppColors.error : AppColors.border),
                      onSelected: disabled
                          ? null
                          : (_) {
                              state.didChange(option);
                              if (onChanged != null) onChanged(option);
                            },
                    );
                  }).toList(),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(state.errorText!, style: errorTextStyle),
                  ),
              ],
            );
          },
        );
}

/// A date picker that works inside a Form, so it can be validated.
class DateField extends FormField<DateTime> {
  DateField({
    super.key,
    required String label,
    super.initialValue,
    super.validator,
    ValueChanged<DateTime>? onChanged,
  }) : super(
          builder: (state) {
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                final picked = await showDatePicker(
                  context: state.context,
                  initialDate: state.value ?? DateTime.now(),
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                );
                if (picked != null) {
                  state.didChange(picked);
                  if (onChanged != null) onChanged(picked);
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: label,
                  errorText: state.errorText,
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(state.value == null ? 'Choose a date' : formatDate(state.value!)),
              ),
            );
          },
        );
}
