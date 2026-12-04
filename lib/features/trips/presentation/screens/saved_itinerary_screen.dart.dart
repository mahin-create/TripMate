import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tripmate/core/theme/app_theme.dart';
import 'package:tripmate/features/trips/presentation/screens/regenerate_activity_preview_screen.dart';
import 'package:tripmate/features/trips/presentation/screens/regenerate_day_preview_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/trip_model.dart';
import '../../data/models/itinerary_model.dart';
import '../../data/repositories/trip_repository.dart';
import '../widgets/itinerary_booking_notice.dart';

class SavedItineraryScreen extends StatefulWidget {
  final TripModel trip;

  const SavedItineraryScreen({super.key, required this.trip});

  @override
  State<SavedItineraryScreen> createState() => _SavedItineraryScreenState();
}

class _SavedItineraryScreenState extends State<SavedItineraryScreen> {
  late Future<ItineraryModel> _itineraryFuture;

  static const Color primary = AppTheme.primaryColor;
  static const Color background = AppTheme.backgroundColor;

  @override
  void initState() {
    super.initState();
    _itineraryFuture = _loadItinerary();
  }

  Future<ItineraryModel> _loadItinerary() async {
    final repository = TripRepository(Supabase.instance.client);

    final json = await repository.getSavedItinerary(widget.trip.id);

    return ItineraryModel.fromJson(json);
  }

  Future<void> _openRegeneratePreview(
    ItineraryModel itinerary,
    ItineraryDay day,
  ) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RegenerateDayPreviewScreen(
          trip: widget.trip,
          originalItinerary: itinerary,
          selectedDay: day,
        ),
      ),
    );

    if (updated == true && mounted) {
      setState(() {
        _itineraryFuture = _loadItinerary();
      });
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
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Your Journey',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: background,
        elevation: 0,
      ),
      body: FutureBuilder<ItineraryModel>(
        future: _itineraryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 54,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text('Unable to load saved itinerary'),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _itineraryFuture = _loadItinerary();
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _buildHero(widget.trip.destination),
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
                (entry) => _buildDay(data, entry.value, entry.key),
              ),
              const SizedBox(height: 16),
              _buildTips(data.travelTips),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHero(String destination) {
    final startDate =
        '${widget.trip.startDate.day}/${widget.trip.startDate.month}/'
        '${widget.trip.startDate.year}';
    final endDate =
        '${widget.trip.endDate.day}/${widget.trip.endDate.month}/'
        '${widget.trip.endDate.year}';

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
                Text(
                  '$startDate - $endDate',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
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

  Widget _buildDay(ItineraryModel itinerary, ItineraryDay day, int index) {
    const colors = AppTheme.accentPalette;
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
                  itinerary,
                  day,
                  'morning',
                  'Morning',
                  day.morning,
                  Icons.wb_sunny_rounded,
                  AppTheme.amberAccentColor,
                ),
                _buildPeriod(
                  itinerary,
                  day,
                  'afternoon',
                  'Afternoon',
                  day.afternoon,
                  Icons.sunny_snowing,
                  AppTheme.orangeAccentColor,
                ),
                _buildPeriod(
                  itinerary,
                  day,
                  'evening',
                  'Evening',
                  day.evening,
                  Icons.nights_stay_rounded,
                  AppTheme.purpleAccentColor,
                ),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: () => _openRegeneratePreview(itinerary, day),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Regenerate This Day'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.blueAccentColor,
                    side: const BorderSide(color: Color(0xFFC9D6F1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriod(
    ItineraryModel itinerary,
    ItineraryDay day,
    String period,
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
          ...activities.asMap().entries.map((entry) {
            final index = entry.key;
            final activity = entry.value;

            return Container(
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

                        const SizedBox(height: 6),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () {
                              _openGoogleMaps(
                                '${activity.title}, ${widget.trip.destination}',
                              );
                            },
                            icon: const Icon(Icons.map_outlined, size: 18),
                            label: const Text('View on Google Maps'),
                            style: TextButton.styleFrom(
                              foregroundColor: accent,
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      Text(
                        '₹${activity.estimatedCost.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        tooltip: 'Regenerate activity',
                        icon: const Icon(Icons.auto_awesome_rounded),
                        color: accent,
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          final updated = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RegenerateActivityPreviewScreen(
                                trip: widget.trip,
                                originalItinerary: itinerary,
                                selectedDay: day,
                                period: period,
                                activityIndex: index,
                                selectedActivity: activity,
                              ),
                            ),
                          );

                          if (updated == true && mounted) {
                            setState(() {
                              _itineraryFuture = _loadItinerary();
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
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
