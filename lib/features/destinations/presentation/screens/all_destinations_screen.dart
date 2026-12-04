import 'package:flutter/material.dart';

import '../../../../shared/widgets/destination_card.dart';

class AllDestinationsScreen extends StatelessWidget {
  final List<Map<String, String>> destinations;

  const AllDestinationsScreen({super.key, required this.destinations});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Destinations')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: destinations.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (context, index) {
          final destination = destinations[index];

          return DestinationCard(
            name: destination['name']!,
            location: destination['location']!,
            category: destination['category']!,
            imageUrl: destination['image']!,
          );
        },
      ),
    );
  }
}
