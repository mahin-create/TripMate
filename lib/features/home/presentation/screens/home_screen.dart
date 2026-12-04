import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tripmate/features/destinations/presentation/screens/all_destinations_screen.dart';
import 'package:tripmate/features/home/data/destinations.dart';
import 'package:tripmate/features/travel_inspiration/presentation/screens/travel_inspiration_page.dart';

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

  final List<Map<String, String>> destinations = DestinationsData.destinations;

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

      final count = filteredDestinations.length;
      if (count <= 4) return;

      setState(() {
        popularStartIndex = (popularStartIndex + 4) % count;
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
                        popularStartIndex = 0;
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
    final filtered = filteredDestinations;

    if (filtered.length <= 4) {
      return filtered;
    }

    final start = popularStartIndex % filtered.length;

    return List.generate(
      4,
      (index) => filtered[(start + index) % filtered.length],
    );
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
                    setState(() {
                      popularStartIndex = 0;
                    });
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

                // Travel Inspiration section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Travel Inspiration',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkColor,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        context.push('/travel-inspiration');
                      },
                      child: const Text(
                        'Explore',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TravelInspirationPage(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 55,
                          width: 55,
                          decoration: BoxDecoration(
                            color: AppTheme.orangeAccentColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.travel_explore_rounded,
                            color: AppTheme.orangeAccentColor,
                            size: 30,
                          ),
                        ),

                        const SizedBox(width: 14),

                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Discover somewhere new',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppTheme.darkColor,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Explore beautiful destinations and find inspiration for your next journey.',
                                style: TextStyle(
                                  color: AppTheme.mutedColor,
                                  fontSize: 11,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 17,
                          color: AppTheme.primaryColor,
                        ),
                      ],
                    ),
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
          if (index == 1) {
            context.push('/explore-screen', extra: false);
            return;
          }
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
