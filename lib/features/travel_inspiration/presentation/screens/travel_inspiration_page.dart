import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/inspiration_destination.dart';
import '../../data/static_data/inspiration_data.dart';
import 'inspiration_destination_details_page.dart';

class TravelInspirationPage extends StatefulWidget {
  const TravelInspirationPage({super.key});

  @override
  State<TravelInspirationPage> createState() => _TravelInspirationPageState();
}

class _TravelInspirationPageState extends State<TravelInspirationPage> {
  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';

  static const Color backgroundColor = AppTheme.backgroundColor;

  late final List<String> categories = [
    'All',
    ...InspirationData.destinations
        .map((destination) => destination.category)
        .toSet(),
  ];

  final List<InspirationDestination> destinations =
      InspirationData.destinations;

  List<InspirationDestination> get filteredDestinations {
    final query = searchController.text.trim().toLowerCase();

    return destinations.where((destination) {
      final matchesSearch =
          query.isEmpty ||
          destination.name.toLowerCase().contains(query) ||
          destination.location.toLowerCase().contains(query) ||
          destination.category.toLowerCase().contains(query) ||
          destination.description.toLowerCase().contains(query);

      final matchesCategory =
          selectedCategory == 'All' || destination.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  Color _categoryColor(String category) {
    return AppTheme.travelAccentFor(category);
  }

  Color get _activeAccent => AppTheme.travelAccentFor(selectedCategory);

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openDestinationDetails(InspirationDestination destination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            InspirationDestinationDetailsPage(destination: destination),
      ),
    );
  }

  Widget networkImage(String imageUrl, {double? height, double? width}) {
    return Image.network(
      imageUrl,
      height: height,
      width: width,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return Container(
          height: height,
          width: width,
          color: _activeAccent.withValues(alpha: 0.1),
          alignment: Alignment.center,
          child: CircularProgressIndicator(color: _activeAccent),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: width,
          color: _activeAccent.withValues(alpha: 0.14),
          alignment: Alignment.center,
          child: Icon(
            Icons.image_not_supported_outlined,
            color: _activeAccent,
            size: 35,
          ),
        );
      },
    );
  }

  Widget buildSearchBox() {
    return TextField(
      controller: searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search destinations, places...',
        prefixIcon: Icon(Icons.search, color: _activeAccent),
        suffixIcon: searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  searchController.clear();
                  setState(() {});
                },
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget buildCategoryFilters() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            selectedColor: _categoryColor(category),
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : AppTheme.textColor,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) {
              setState(() {
                selectedCategory = category;
              });
            },
          );
        },
      ),
    );
  }

  Widget buildFeaturedDestination() {
    final featured = InspirationData.featured;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 270,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            networkImage(featured.image),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
            Positioned(
              top: 18,
              left: 18,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  featured.tag,
                  style: TextStyle(
                    color: _activeAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        featured.location,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    featured.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    featured.description,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDestinationCard(InspirationDestination destination) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => openDestinationDetails(destination),
          child: SizedBox(
            height: 230,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Destination image as the card background
                networkImage(
                  destination.image,
                  height: 230,
                  width: double.infinity,
                ),

                // Gradient overlay for text visibility
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black26,
                        Colors.transparent,
                        Colors.black87,
                      ],
                      stops: [0.0, 0.35, 1.0],
                    ),
                  ),
                ),

                // Destination category tag
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      destination.tag,
                      style: TextStyle(
                        color: _categoryColor(destination.category),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),

                // Arrow button
                Positioned(
                  top: 14,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _categoryColor(destination.category),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),

                // Destination information over background
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white70,
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              destination.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text(
                        destination.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredDestinations;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: Text(
          'Travel Inspiration',
          style: TextStyle(color: _activeAccent, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: _activeAccent),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text(
            'Explore beyond the ordinary.',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              height: 1.2,
              color: _activeAccent,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find places, experiences and ideas for your next adventure.',
            style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 22),

          buildSearchBox(),

          const SizedBox(height: 18),

          buildCategoryFilters(),

          const SizedBox(height: 25),

          if (searchController.text.isEmpty && selectedCategory == 'All') ...[
            buildFeaturedDestination(),
            const SizedBox(height: 28),
          ],

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Discover destinations',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _activeAccent,
                ),
              ),
              Text(
                '${results.length} places',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.mutedColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 45),
              child: Column(
                children: [
                  Icon(Icons.travel_explore, size: 50, color: _activeAccent),
                  SizedBox(height: 12),
                  Text(
                    'No destinations found',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Try another search or category.',
                    style: TextStyle(color: AppTheme.mutedColor),
                  ),
                ],
              ),
            )
          else
            ...results.map(
              (destination) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: buildDestinationCard(destination),
              ),
            ),
        ],
      ),
    );
  }
}
