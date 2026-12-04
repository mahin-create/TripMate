import 'package:flutter/material.dart';

import '../../data/models/inspiration_destination.dart';
import 'inspiration_destination_details_page.dart';

class TravelInspirationPage extends StatefulWidget {
  const TravelInspirationPage({super.key});

  @override
  State<TravelInspirationPage> createState() => _TravelInspirationPageState();
}

class _TravelInspirationPageState extends State<TravelInspirationPage> {
  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';

  static const Color primaryColor = Color(0xFF164E45);
  static const Color backgroundColor = Color(0xFFF7F7F4);

  final List<String> categories = [
    'All',
    'Nature',
    'Mountains',
    'Beach',
    'Adventure',
    'Culture',
  ];

  final List<InspirationDestination> destinations = const [
    InspirationDestination(
      name: 'Munnar',
      location: 'Kerala, India',
      description: 'Explore beautiful tea gardens and misty hills.',
      image:
          'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=900',
      category: 'Nature',
      tag: 'PEACEFUL ESCAPE',
    ),
    InspirationDestination(
      name: 'Goa',
      location: 'Goa, India',
      description: 'Relax beside golden beaches and enjoy sunsets.',
      image:
          'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
      category: 'Beach',
      tag: 'BEACH GETAWAY',
    ),
    InspirationDestination(
      name: 'Manali',
      location: 'Himachal Pradesh, India',
      description: 'Discover mountain adventures and scenic valleys.',
      image:
          'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=900',
      category: 'Mountains',
      tag: 'MOUNTAIN ESCAPE',
    ),
    InspirationDestination(
      name: 'Jaipur',
      location: 'Rajasthan, India',
      description: 'Experience royal architecture and vibrant culture.',
      image:
          'https://images.unsplash.com/photo-1477587458883-47145ed94245?w=900',
      category: 'Culture',
      tag: 'CULTURAL JOURNEY',
    ),
    InspirationDestination(
      name: 'Ooty',
      location: 'Tamil Nadu, India',
      description: 'Enjoy cool weather, gardens and beautiful landscapes.',
      image:
          'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=900',
      category: 'Nature',
      tag: 'NATURE RETREAT',
    ),
    InspirationDestination(
      name: 'Ladakh',
      location: 'Ladakh, India',
      description: 'Explore dramatic landscapes and thrilling journeys.',
      image:
          'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=900',
      category: 'Adventure',
      tag: 'ADVENTURE AWAITS',
    ),
  ];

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
          color: Colors.grey.shade200,
          alignment: Alignment.center,
          child: const CircularProgressIndicator(color: primaryColor),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: width,
          color: Colors.grey.shade300,
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey,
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
        prefixIcon: const Icon(Icons.search, color: primaryColor),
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
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            selectedColor: primaryColor,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.black87,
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 270,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            networkImage(
              'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?w=1200',
            ),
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
                child: const Text(
                  "EDITOR'S PICK",
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.white, size: 16),
                      SizedBox(width: 5),
                      Text(
                        'Tamil Nadu, India',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Find your next\nbeautiful escape.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Discover places that make every journey unforgettable.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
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
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openDestinationDetails(destination),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Stack(
                  children: [
                    networkImage(
                      destination.image,
                      height: 155,
                      width: double.infinity,
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          destination.tag,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            destination.location,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Text(
                      destination.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Text(
                          'Explore destination',
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 5),
                        Icon(
                          Icons.arrow_forward,
                          color: primaryColor,
                          size: 14,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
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
        title: const Text(
          'Travel Inspiration',
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: primaryColor),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          const Text(
            'Explore beyond the ordinary.',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              height: 1.2,
              color: primaryColor,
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
              const Text(
                'Discover destinations',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              Text(
                '${results.length} places',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),

          const SizedBox(height: 16),

          if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 45),
              child: Column(
                children: [
                  Icon(Icons.travel_explore, size: 50, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'No destinations found',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Try another search or category.',
                    style: TextStyle(color: Colors.grey),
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
