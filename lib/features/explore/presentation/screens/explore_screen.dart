import 'package:flutter/material.dart';
import 'package:tripmate/features/explore/presentation/screens/destination_details_screen.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/constants/destination_image_data.dart';
import '../../data/models/explore_destination.dart';
import '../../data/services/explore_service.dart';

class ExploreScreen extends StatefulWidget {
  final bool showBottomNavigationBar;

  const ExploreScreen({super.key, required this.showBottomNavigationBar});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ExploreService _exploreService = ExploreService();

  List<ExploreDestination> _destinations = [];

  bool _isLoading = false;
  String? _errorMessage;

  Color get _activeAccent => AppTheme.travelAccentFor(_searchController.text);

  Future<void> _searchDestinations() async {
    final prompt = _searchController.text.trim();

    if (prompt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter what you want to explore')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _destinations = [];
    });

    try {
      final results = await _exploreService.searchDestinations(prompt);

      if (!mounted) return;

      setState(() {
        _destinations = results;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        foregroundColor: _activeAccent,
        title: const Text(
          'Explore',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText:
                    'Where would you like to explore?\n'
                    'Example: Peaceful places in Tamil Nadu',
                prefixIcon: Icon(Icons.search, color: _activeAccent),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: _activeAccent.withValues(alpha: 0.3),
                  ),
                ),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _searchDestinations(),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _searchDestinations,
                icon: const Icon(Icons.explore),
                label: const Text('Explore Destinations'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeAccent,
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (_isLoading)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: _activeAccent),
                      const SizedBox(height: 16),
                      const Text('Discovering destinations...'),
                    ],
                  ),
                ),
              )
            else if (_errorMessage != null)
              Expanded(
                child: Center(
                  child: Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _activeAccent),
                  ),
                ),
              )
            else if (_destinations.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'Describe your travel interests to discover places.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.mutedColor),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _destinations.length,
                  itemBuilder: (context, index) {
                    final destination = _destinations[index];

                    return _destinationCard(destination);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _destinationCard(ExploreDestination destination) {
    final categoryColor = AppTheme.travelAccentFor(
      destination.destinationType.join(' '),
    );

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DestinationDetailsScreen(destination: destination),
          ),
        );
      },
      child: Container(
        height: 240,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppTheme.darkColor.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                DestinationImageData.imageFor(destination),
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return Container(
                    color: categoryColor.withValues(alpha: 0.1),
                    child: Center(
                      child: CircularProgressIndicator(color: categoryColor),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) {
                  return Container(
                    color: categoryColor.withValues(alpha: 0.18),
                    child: Icon(
                      Icons.landscape,
                      size: 70,
                      color: categoryColor,
                    ),
                  );
                },
              ),

              // Gradient overlay
              const DecoratedBox(
                decoration: BoxDecoration(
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

              // Category
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    destination.destinationType.isNotEmpty
                        ? destination.destinationType.first
                        : 'Explore',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),

              // Destination information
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
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: Colors.white70,
                          size: 17,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${destination.district}, ${destination.state}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward, color: Colors.white),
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
}
