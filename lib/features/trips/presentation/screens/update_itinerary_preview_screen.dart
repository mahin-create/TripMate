import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tripmate/core/theme/app_theme.dart';

import '../../data/models/trip_model.dart';
import '../../data/models/itinerary_model.dart';
import '../../data/repositories/trip_repository.dart';
import '../../data/services/itinerary_api_service.dart';
import '../widgets/itinerary_booking_notice.dart';

class UpdateItineraryPreviewScreen extends StatefulWidget {
  final TripModel updatedTrip;

  const UpdateItineraryPreviewScreen({super.key, required this.updatedTrip});

  @override
  State<UpdateItineraryPreviewScreen> createState() =>
      _UpdateItineraryPreviewScreenState();
}

class _UpdateItineraryPreviewScreenState
    extends State<UpdateItineraryPreviewScreen> {
  ItineraryModel? itinerary;
  bool loading = true;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    try {
      final trip = widget.updatedTrip;

      final result = await ItineraryApiService().generateItinerary({
        'starting_location': trip.startingLocation,
        'destination': trip.destination,
        'start_date': trip.startDate.toIso8601String().split('T').first,
        'end_date': trip.endDate.toIso8601String().split('T').first,
        'travellers': trip.travellers,
        'budget': trip.budget,
        'transport': trip.transport,
        'accommodation': trip.accommodation,
        'travel_type': trip.travelType,
        'interests': trip.interests,
      });

      if (!mounted) return;

      setState(() {
        itinerary = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _confirmUpdate() async {
    if (itinerary == null || saving) return;

    setState(() => saving = true);

    try {
      final repository = TripRepository(Supabase.instance.client);

      await repository.updateTripWithItinerary(
        trip: widget.updatedTrip,
        itinerary: itinerary!.toJson(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Trip and itinerary updated successfully!'),
        ),
      );

      context.go('/my-trips');
    } catch (e) {
      if (!mounted) return;

      setState(() => saving = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = itinerary;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(title: const Text('Updated Itinerary Preview')),
      body: loading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Regenerating your itinerary...'),
                ],
              ),
            )
          : error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          loading = true;
                          error = null;
                        });
                        _generate();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.purpleAccentColor,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : data == null
          ? const Center(child: Text('No itinerary generated'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Container(
                  height: 190,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppTheme.primaryColor,
                        AppTheme.blueAccentColor,
                        AppTheme.purpleAccentColor,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        data.destination,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Your refreshed travel plan',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(data.tripSummary),
                const SizedBox(height: 12),
                Card(
                  color: const Color(0xFFEAF0FC),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.currency_rupee,
                        color: AppTheme.blueAccentColor,
                      ),
                    ),
                    title: const Text('Estimated trip cost'),
                    subtitle: Text(data.budgetNote),
                    trailing: Text(
                      '₹${data.totalEstimatedCost.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const ItineraryBookingNotice(),
                const SizedBox(height: 16),
                ...data.days.asMap().entries.map(
                  (entry) => _buildDay(entry.value, entry.key),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEAF0FC), Color(0xFFF5F0FF)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.lightbulb_rounded,
                            color: AppTheme.purpleAccentColor,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Travel Tips',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...data.travelTips.map(
                        (tip) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppTheme.blueAccentColor,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(tip)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: loading || error != null || data == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: saving ? null : _confirmUpdate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.blueAccentColor,
                      foregroundColor: Colors.white,
                    ),
                    child: saving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Confirm Update'),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildDay(ItineraryDay day, int index) {
    final accent =
        AppTheme.accentPalette[index % AppTheme.accentPalette.length];

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            color: accent.withValues(alpha: 0.12),
            child: Row(
              children: [
                Icon(Icons.calendar_month_rounded, color: accent),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Day ${day.day} • ${day.date}',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '₹${day.estimatedDailyCost.toStringAsFixed(0)}',
                  style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildPeriod('Morning', day.morning, AppTheme.amberAccentColor),
                _buildPeriod(
                  'Afternoon',
                  day.afternoon,
                  AppTheme.orangeAccentColor,
                ),
                _buildPeriod(
                  'Evening',
                  day.evening,
                  AppTheme.purpleAccentColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriod(
    String title,
    List<ItineraryActivity> activities,
    Color accent,
  ) {
    if (activities.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: accent, fontWeight: FontWeight.bold),
          ),
          ...activities.map(
            (activity) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.place_outlined, color: accent),
              title: Text(activity.title),
              subtitle: Text('${activity.time}\n${activity.description}'),
              isThreeLine: true,
              trailing: Text(
                '₹${activity.estimatedCost.toStringAsFixed(0)}',
                style: TextStyle(color: accent, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
