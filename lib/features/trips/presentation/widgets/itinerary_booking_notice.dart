import 'package:flutter/material.dart';
import 'package:tripmate/core/theme/app_theme.dart';

class ItineraryBookingNotice extends StatelessWidget {
  const ItineraryBookingNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.orangeAccentColor;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.hotel_outlined, color: accent),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Accommodation reminder',
                  style: TextStyle(
                    color: AppTheme.darkColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'This is a suggested travel plan only. You must search for '
                  'and book your hotel or accommodation yourself; nothing is '
                  'reserved or booked by TripMate.',
                  style: TextStyle(color: AppTheme.textColor, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
