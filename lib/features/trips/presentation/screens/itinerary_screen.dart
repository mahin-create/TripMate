import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tripmate/core/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/itinerary_model.dart';
import '../../data/services/itinerary_api_service.dart';
import '../../domain/entities/trip_draft.dart';
import '../bloc/trip_bloc.dart';
import '../bloc/trip_state.dart';
import '../widgets/itinerary_booking_notice.dart';

class ItineraryScreen extends StatefulWidget {
  final TripDraft tripDraft;

  const ItineraryScreen({super.key, required this.tripDraft});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  final ItineraryApiService _service = ItineraryApiService();

  ItineraryModel? itinerary;
  bool loading = true;
  bool _savingTrip = false;
  String? error;

  static const Color primary = AppTheme.primaryColor;
  static const Color background = AppTheme.backgroundColor;

  @override
  void initState() {
    super.initState();
    generate();
  }

  Future<void> generate() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final draft = widget.tripDraft;

      final result = await _service.generateItinerary({
        'starting_location': draft.startingLocation,
        'destination': draft.destination,
        'start_date': DateFormat('yyyy-MM-dd').format(draft.startDate),
        'end_date': DateFormat('yyyy-MM-dd').format(draft.endDate),
        'travellers': draft.travellers,
        'budget': draft.budget,
        'transport': draft.transport,
        'accommodation': draft.accommodation,
        'travel_type': draft.travelType,
        'interests': draft.interests,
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

  Future<void> _saveTrip() async {
    if (itinerary == null || _savingTrip) return;

    setState(() => _savingTrip = true);

    try {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Trip saved successfully!')));

      context.go('/my-trips');
    } catch (e) {
      if (!mounted) return;

      setState(() => _savingTrip = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save trip: $e')));
    }
  }

  Future<void> _openGoogleMaps(String placeName) async {
    final Uri url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(placeName)}',
    );

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final data = itinerary;

    return BlocListener<TripBloc, TripState>(
      listener: (context, state) {
        if (!_savingTrip) return;

        if (state is TripOperationSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          context.go('/my-trips');
        } else if (state is TripError) {
          setState(() => _savingTrip = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: const Text(
            'Your Journey',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: background,
          elevation: 0,
          actions: [
            if (!loading)
              IconButton(
                tooltip: 'Regenerate itinerary',
                onPressed: generate,
                icon: const Icon(Icons.refresh_rounded),
              ),
          ],
        ),
        body: Stack(
          children: [
            if (loading)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: primary),
                    SizedBox(height: 16),
                    Text('AI is planning your journey...'),
                  ],
                ),
              )
            else if (error != null)
              _buildError()
            else if (data == null)
              const Center(child: Text('No itinerary available'))
            else
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _buildHero(data.destination),
                  const SizedBox(height: 18),
                  _buildSummary(data),
                  const SizedBox(height: 12),
                  const ItineraryBookingNotice(),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Icon(Icons.route_rounded, color: primary),
                      const SizedBox(width: 8),
                      Text(
                        'Your travel plan',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...data.days.asMap().entries.map(
                    (entry) => _buildDay(entry.value, entry.key),
                  ),
                  const SizedBox(height: 16),
                  _buildTips(data.travelTips),
                ],
              ),
            if (_savingTrip)
              const Positioned.fill(
                child: ColoredBox(
                  color: Colors.black26,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
        bottomNavigationBar: data == null || loading || error != null
            ? null
            : SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  color: background,
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _savingTrip ? null : _saveTrip,
                      icon: const Icon(Icons.bookmark_added_rounded),
                      label: Text(
                        _savingTrip ? 'Saving Trip...' : 'Save My Trip',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.blueAccentColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 54, color: Colors.red),
            const SizedBox(height: 12),
            const Text('Could not create your itinerary'),
            const SizedBox(height: 8),
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: generate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.purpleAccentColor,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(String destination) {
    return Container(
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.blueAccentColor,
            AppTheme.purpleAccentColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -25,
            child: Icon(
              Icons.travel_explore_rounded,
              size: 190,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Row(
                  children: [
                    Icon(Icons.explore_rounded, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'YOUR NEXT ADVENTURE',
                      style: TextStyle(
                        color: Colors.white70,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  destination,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Explore • Discover • Enjoy',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(ItineraryModel data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: primary),
              SizedBox(width: 8),
              Text(
                'Trip Overview',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            data.tripSummary,
            style: const TextStyle(height: 1.5, color: AppTheme.textColor),
          ),
          const Divider(height: 28),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.currency_rupee, color: primary),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Estimated trip cost',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '₹${data.totalEstimatedCost.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 22,
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(data.budgetNote, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  Widget _buildDay(ItineraryDay day, int index) {
    final colors = AppTheme.accentPalette;

    final accent = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.09),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_month_rounded, color: accent),
                const SizedBox(width: 10),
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
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                _buildPeriod(
                  'Morning',
                  day.morning,
                  Icons.wb_sunny_rounded,
                  AppTheme.amberAccentColor,
                ),
                _buildPeriod(
                  'Afternoon',
                  day.afternoon,
                  Icons.sunny_snowing,
                  AppTheme.orangeAccentColor,
                ),
                _buildPeriod(
                  'Evening',
                  day.evening,
                  Icons.nights_stay_rounded,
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
    IconData icon,
    Color accent,
  ) {
    if (activities.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(color: accent, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...activities.map(
            (activity) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.12)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on_outlined, color: accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activity.time,
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activity.description,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () {
                              _openGoogleMaps(
                                '${activity.title}, ${widget.tripDraft.destination}',
                              );
                            },
                            icon: const Icon(Icons.map_outlined, size: 18),
                            label: const Text('View on Google Maps'),
                            style: TextButton.styleFrom(
                              foregroundColor: accent,
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '₹${activity.estimatedCost.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTips(List<String> tips) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF0FC), Color(0xFFF5F0FF)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_rounded, color: AppTheme.purpleAccentColor),
              SizedBox(width: 8),
              Text(
                'Travel Tips',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...tips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 18,
                    color: AppTheme.blueAccentColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(tip)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
