import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tripmate/core/theme/app_theme.dart';

import '../../data/models/trip_model.dart';
import '../../data/models/itinerary_model.dart';
import '../bloc/itinerary_bloc.dart';
import '../bloc/itinerary_event.dart';
import '../bloc/itinerary_state.dart';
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
  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    context.read<ItineraryBloc>().add(
      GenerateUpdatedItineraryEvent(widget.updatedTrip),
    );
  }

  void _confirmUpdate() {
    final itinerary = context.read<ItineraryBloc>().state.itinerary;
    if (itinerary == null) return;

    context.read<ItineraryBloc>().add(
      SaveUpdatedItineraryEvent(trip: widget.updatedTrip, itinerary: itinerary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itineraryState = context.watch<ItineraryBloc>().state;
    final data = itineraryState.itinerary;
    final loading = itineraryState.status == ItineraryStatus.loading;
    final saving = itineraryState.status == ItineraryStatus.saving;
    final error = itineraryState.status == ItineraryStatus.failure
        ? itineraryState.errorMessage
        : null;

    return BlocListener<ItineraryBloc, ItineraryState>(
      listener: (context, state) {
        if (state.status == ItineraryStatus.saved) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Trip and itinerary updated successfully!'),
            ),
          );
          context.go('/my-trips');
        } else if (state.status == ItineraryStatus.saveFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Update failed: ${state.errorMessage}')),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(title: const Text('Updated Itinerary Preview')),
        body: Stack(
          children: [
            if (loading)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Regenerating your itinerary...'),
                  ],
                ),
              )
            else if (error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _generate,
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
            else if (data == null)
              const Center(child: Text('No itinerary generated'))
            else
              ListView(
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
            if (saving)
              const Positioned.fill(
                child: ColoredBox(
                  color: Colors.black26,
                  child: Center(child: CircularProgressIndicator()),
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
                      child: const Text('Confirm Update'),
                    ),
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
