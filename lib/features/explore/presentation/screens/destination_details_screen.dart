import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/constants/destination_image_data.dart';
import '../../data/models/explore_destination.dart';

class DestinationDetailsScreen extends StatelessWidget {
  final ExploreDestination destination;

  const DestinationDetailsScreen({super.key, required this.destination});

  Color get _categoryColor => AppTheme.travelAccentFor(
    [
      destination.name,
      destination.description,
      destination.destinationType.join(' '),
      destination.attractions.join(' '),
    ].join(' '),
  );

  Future<void> _openGoogleMaps() async {
    final query = Uri.encodeComponent(destination.mapsQuery);

    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not open Google Maps');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,

            // White toolbar when collapsed
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,

            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              title: Text(
                destination.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    DestinationImageData.imageFor(destination),
                    fit: BoxFit.cover,

                    // Loading indicator
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }

                      return Container(
                        color: Colors.white,
                        alignment: Alignment.center,
                        child: CircularProgressIndicator(
                          color: _categoryColor,
                          strokeWidth: 3,
                        ),
                      );
                    },

                    // Image loading error fallback
                    errorBuilder: (_, __, ___) {
                      return Container(
                        color: Colors.white,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.landscape,
                          size: 80,
                          color: _categoryColor,
                        ),
                      );
                    },
                  ),

                  // Gradient overlay for image title readability
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black38,
                          Colors.transparent,
                          Colors.black87,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on, color: _categoryColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${destination.district}, ${destination.state}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Text(
                    destination.description,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textColor,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Attractions',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkColor,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...destination.attractions.map(
                    (attraction) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.location_on_outlined,
                        color: _categoryColor,
                      ),
                      title: Text(attraction),
                    ),
                  ),

                  const SizedBox(height: 24),

                  _info(
                    context,
                    Icons.calendar_month,
                    'Best time to visit',
                    destination.bestTimeToVisit,
                  ),

                  _info(
                    context,
                    Icons.schedule,
                    'Recommended duration',
                    destination.recommendedDuration,
                  ),

                  _info(
                    context,
                    Icons.account_balance_wallet_outlined,
                    'Estimated budget',
                    destination.estimatedBudget,
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _openGoogleMaps,
                          icon: const Icon(Icons.map_outlined),
                          label: const Text('Google Maps'),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.push(
                              '/create-trip',
                              extra: destination.name,
                            );
                          },
                          icon: const Icon(Icons.flight_takeoff),
                          label: const Text('Plan Trip'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _categoryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) {
    final accentColor = switch (title) {
      'Best time to visit' => AppTheme.blueAccentColor,
      'Recommended duration' => AppTheme.purpleAccentColor,
      _ => AppTheme.amberAccentColor,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: accentColor),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 5),

                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
