import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/inspiration_destination.dart';

class InspirationDestinationDetailsPage extends StatelessWidget {
  final InspirationDestination destination;

  const InspirationDestinationDetailsPage({
    super.key,
    required this.destination,
  });

  List<String> get highlights {
    switch (destination.category.toLowerCase()) {
      case 'nature':
        return [
          'Explore scenic natural landscapes',
          'Enjoy peaceful surroundings',
          'Capture beautiful photographs',
        ];
      case 'mountains':
        return [
          'Enjoy mountain views',
          'Explore scenic viewpoints',
          'Experience a relaxing getaway',
        ];
      case 'beach':
        return [
          'Enjoy the coastline',
          'Relax beside the sea',
          'Explore nearby attractions',
        ];
      case 'adventure':
        return [
          'Explore outdoor activities',
          'Discover scenic trails',
          'Experience an adventurous getaway',
        ];
      case 'culture':
        return [
          'Explore local traditions',
          'Discover cultural landmarks',
          'Experience local food and heritage',
        ];
      default:
        return [
          'Explore popular attractions',
          'Discover local experiences',
          'Plan your own itinerary',
        ];
    }
  }

  Color get _categoryColor {
    return AppTheme.travelAccentFor(destination.category);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: _categoryColor,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                destination.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: _categoryColor.withValues(alpha: 0.14),
                  child: Icon(
                    Icons.image_not_supported,
                    color: _categoryColor,
                    size: 60,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _categoryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      destination.tag,
                      style: TextStyle(
                        color: _categoryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    destination.name,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppTheme.darkColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Icon(Icons.location_on, color: _categoryColor, size: 20),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          destination.location,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  _sectionTitle('About this destination'),
                  const SizedBox(height: 10),
                  Text(
                    destination.description,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: AppTheme.textColor,
                    ),
                  ),

                  const SizedBox(height: 26),

                  _sectionTitle('Things to Explore'),
                  const SizedBox(height: 12),

                  ...highlights.map((item) => _highlightItem(item)),

                  const SizedBox(height: 26),

                  _sectionTitle('Travel Tips'),
                  const SizedBox(height: 12),

                  _tipItem(
                    Icons.calendar_month,
                    'Check the local weather and best season before booking.',
                  ),
                  _tipItem(
                    Icons.hotel,
                    'Book accommodation in advance during peak travel periods.',
                  ),
                  _tipItem(
                    Icons.map,
                    'Research nearby attractions and plan your travel route.',
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/create-trip', extra: destination.name);
                      },
                      icon: const Icon(Icons.flight_takeoff),
                      label: const Text(
                        'Plan My Trip',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _categoryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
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

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppTheme.darkColor,
      ),
    );
  }

  Widget _highlightItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: _categoryColor, size: 21),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _tipItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _categoryColor),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(height: 1.5))),
        ],
      ),
    );
  }
}
