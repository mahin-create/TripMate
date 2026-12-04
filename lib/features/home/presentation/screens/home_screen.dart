import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tripmate/features/destinations/presentation/screens/all_destinations_screen.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/destination_card.dart';
import '../../../../shared/widgets/tripmate_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, String>> destinations = [
    {
      'name': 'Ooty',
      'location': 'Tamil Nadu, India',
      'category': 'Nature',
      'image': 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee',
    },
    {
      'name': 'Munnar',
      'location': 'Kerala, India',
      'category': 'Mountains',
      'image': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470',
    },
    {
      'name': 'Kodaikanal',
      'location': 'Tamil Nadu, India',
      'category': 'Adventure',
      'image': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b',
    },
    {
      'name': 'Goa',
      'location': 'Goa, India',
      'category': 'Beach',
      'image': 'https://images.unsplash.com/photo-1519046904884-53103b34b206',
    },
    {
      'name': 'Coorg',
      'location': 'Karnataka, India',
      'category': 'Nature',
      'image': 'https://images.unsplash.com/photo-1448375240586-882707db888b',
    },
    {
      'name': 'Jaipur',
      'location': 'Rajasthan, India',
      'category': 'Culture',
      'image': 'https://images.unsplash.com/photo-1477587458883-47145ed94245',
    },
    {
      'name': 'Manali',
      'location': 'Himachal Pradesh, India',
      'category': 'Mountains',
      'image': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b',
    },
    {
      'name': 'Alleppey',
      'location': 'Kerala, India',
      'category': 'Nature',
      'image': 'https://images.unsplash.com/photo-1518837695005-2083093ee35b',
    },
    {
      'name': 'Pondicherry',
      'location': 'Tamil Nadu, India',
      'category': 'Beach',
      'image': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e',
    },
    {
      'name': 'Ladakh',
      'location': 'Ladakh, India',
      'category': 'Adventure',
      'image': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b',
    },
    {
      'name': 'Shimla',
      'location': 'Himachal Pradesh, India',
      'category': 'Mountains',
      'image': 'https://images.unsplash.com/photo-1519681393784-d120267933ba',
    },
    {
      'name': 'Andaman',
      'location': 'Andaman and Nicobar, India',
      'category': 'Beach',
      'image': 'https://images.unsplash.com/photo-1519046904884-53103b34b206',
    },
    {
      'name': 'Wayanad',
      'location': 'Kerala, India',
      'category': 'Nature',
      'image': 'https://images.unsplash.com/photo-1448375240586-882707db888b',
    },
    {
      'name': 'Rishikesh',
      'location': 'Uttarakhand, India',
      'category': 'Adventure',
      'image': 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee',
    },
    {
      'name': 'Agra',
      'location': 'Uttar Pradesh, India',
      'category': 'Culture',
      'image': 'https://images.unsplash.com/photo-1564507592333-c60657eea523',
    },
    {
      'name': 'Darjeeling',
      'location': 'West Bengal, India',
      'category': 'Mountains',
      'image': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470',
    },
  ];

  String selectedCategory = 'All';

  int popularStartIndex = 0;

  Timer? destinationTimer;

  List<Map<String, String>> get filteredDestinations {
    final query = searchController.text.trim().toLowerCase();

    return destinations.where((destination) {
      final matchesSearch =
          query.isEmpty ||
          destination['name']!.toLowerCase().contains(query) ||
          destination['location']!.toLowerCase().contains(query) ||
          destination['category']!.toLowerCase().contains(query);

      final matchesCategory =
          selectedCategory == 'All' ||
          destination['category']!.toLowerCase() ==
              selectedCategory.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    destinationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || searchController.text.isNotEmpty) return;

      setState(() {
        popularStartIndex = (popularStartIndex + 4) % destinations.length;
      });
    });
  }

  @override
  void dispose() {
    destinationTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be available in a future phase.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showCategoryFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        const categories = [
          'All',
          'Nature',
          'Mountains',
          'Adventure',
          'Beach',
          'Culture',
        ];

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Destinations',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: categories.map((category) {
                  return ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });

                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  List<Map<String, String>> get popularDestinations {
    return filteredDestinations;
  }

  @override
  Widget build(BuildContext context) {
    final popular = popularDestinations;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppTheme.primaryColor,
                            AppTheme.blueAccentColor,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.explore_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),

                    const SizedBox(width: 10),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TripMate',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkColor,
                            ),
                          ),
                          Text(
                            'Explore. Discover. Travel.',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.mutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        showComingSoon('Notifications');
                      },
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: AppTheme.darkColor,
                        size: 27,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Welcome text
                const Text(
                  'Hello, Traveller! 👋',
                  style: TextStyle(color: AppTheme.mutedColor, fontSize: 14),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Where would you\nlike to explore?',
                  style: TextStyle(
                    color: AppTheme.darkColor,
                    fontSize: 29,
                    height: 1.25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 22),

                // Search field
                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'Search destinations...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.primaryColor,
                    ),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (searchController.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppTheme.mutedColor,
                            ),
                            onPressed: () {
                              setState(() {
                                searchController.clear();
                              });
                            },
                          ),
                        IconButton(
                          tooltip: 'Filter destinations',
                          icon: Icon(
                            Icons.tune_rounded,
                            color: selectedCategory == 'All'
                                ? AppTheme.primaryColor
                                : AppTheme.orangeAccentColor,
                          ),
                          onPressed: _showCategoryFilter,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // AI Trip Planner banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(35),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              color: Color(0xFFFFD98A),
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'AI POWERED PLANNING',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Your next adventure\nstarts here.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Create personalized trips with your AI travel companion.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 20),

                      ElevatedButton(
                        onPressed: () {
                          context.push('/create-trip');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.amberAccentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Plan My Trip',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Popular destinations heading
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Popular Destinations',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkColor,
                      ),
                    ),

                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AllDestinationsScreen(
                              destinations: filteredDestinations,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'View all',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Destination cards
                if (popular.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 35),
                    child: Center(child: Text('No destinations found.')),
                  )
                else
                  SizedBox(
                    height: 235,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: popular.length,
                      itemBuilder: (context, index) {
                        final destination = popular[index];

                        return DestinationCard(
                          name: destination['name']!,
                          location: destination['location']!,
                          category: destination['category']!,
                          imageUrl: destination['image']!,
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 28),

                // Travel inspiration section
                const Text(
                  'Travel Inspiration',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkColor,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        color: AppTheme.orangeAccentColor,
                        size: 30,
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Discover somewhere new',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Let AI help you find your next favourite destination.',
                              style: TextStyle(
                                color: AppTheme.mutedColor,
                                fontSize: 11,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: TripMateBottomNav(
        currentIndex: 0,
        onTap: (index) {
          if (index == 2) {
            context.push('/my-trips', extra: true);
            return;
          }
          if (index == 3) {
            context.push('/profile', extra: true);
            return;
          }
          if (index != 0) {
            showComingSoon(['Home', 'Explore', 'Saved', 'Profile'][index]);
          }
        },
      ),
    );
  }
}
