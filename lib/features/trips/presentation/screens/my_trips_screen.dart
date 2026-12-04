import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tripmate/core/theme/app_theme.dart';

import '../../../../shared/widgets/tripmate_bottom_nav.dart';
import '../bloc/trip_bloc.dart';
import '../bloc/trip_event.dart';
import '../bloc/trip_state.dart';
import '../../data/models/trip_model.dart';

class MyTripsScreen extends StatefulWidget {
  final bool showBottomNavigationBar;

  const MyTripsScreen({super.key, this.showBottomNavigationBar = false});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  bool _hasLoadedTrips = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TripBloc>().add(const FetchTripsEvent());
      }
    });
  }

  Future<void> _confirmDelete(TripModel trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trip?'),
        content: Text(
          'Are you sure you want to delete your trip to ${trip.destination}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<TripBloc>().add(DeleteTripEvent(trip.id));
    }
  }

  Future<void> _refresh() async {
    context.read<TripBloc>().add(const FetchTripsEvent());
  }

  Widget _tripCard(TripModel trip, int index) {
    final accent =
        AppTheme.accentPalette[index % AppTheme.accentPalette.length];
    final secondaryAccent =
        AppTheme.accentPalette[(index + 1) % AppTheme.accentPalette.length];
    final dateRange =
        '${trip.startDate.day}/${trip.startDate.month}/${trip.startDate.year}'
        ' - ${trip.endDate.day}/${trip.endDate.month}/${trip.endDate.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        onTap: () => context.push('/saved-itinerary', extra: trip),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent, secondaryAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.destination,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const Icon(
                              Icons.my_location_rounded,
                              color: Colors.white70,
                              size: 16,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                'From ${trip.startingLocation}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit Trip',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                    ),
                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                    onPressed: () async {
                      final updated = await context.push<bool>(
                        '/edit-trip',
                        extra: trip,
                      );

                      if (!mounted) return;

                      if (updated == true) {
                        context.read<TripBloc>().add(const FetchTripsEvent());
                      }
                    },
                  ),
                  IconButton(
                    tooltip: 'Delete Trip',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                    ),
                    onPressed: () => _confirmDelete(trip),
                    icon: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _tripInfoBadge(
                        Icons.calendar_month_rounded,
                        dateRange,
                        AppTheme.blueAccentColor,
                      ),
                      _tripInfoBadge(
                        Icons.people_alt_rounded,
                        '${trip.travellers} travellers',
                        AppTheme.purpleAccentColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.amberAccentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_outlined,
                          color: AppTheme.amberAccentColor,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Estimated budget',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          '₹${trip.budget.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trip.interests.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Trip interests',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppTheme.mutedColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: trip.interests.indexed.map((entry) {
                        final interestColor =
                            AppTheme.accentPalette[entry.$1 %
                                AppTheme.accentPalette.length];

                        return Chip(
                          label: Text(entry.$2),
                          visualDensity: VisualDensity.compact,
                          backgroundColor: interestColor.withValues(alpha: 0.1),
                          side: BorderSide(
                            color: interestColor.withValues(alpha: 0.22),
                          ),
                          labelStyle: TextStyle(
                            color: interestColor,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tripInfoBadge(IconData icon, String label, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: accent,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: widget.showBottomNavigationBar
            ? null
            : IconButton(
                tooltip: 'Back to home',
                onPressed: () => context.go('/home'),
                icon: const Icon(Icons.arrow_back),
              ),
        title: const Text('My Trips'),
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: BlocConsumer<TripBloc, TripState>(
        buildWhen: (previous, current) {
          if (current is TripUpdating ||
              current is TripUpdateSuccess ||
              current is TripUpdateError) {
            return false;
          }

          return current is! TripLoading || !_hasLoadedTrips;
        },
        listener: (context, state) {
          if (state is TripsLoaded) {
            _hasLoadedTrips = true;
          }

          if (state is TripOperationSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));

            context.read<TripBloc>().add(const FetchTripsEvent());
          }

          if (state is TripError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is TripLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TripsLoaded) {
            if (state.trips.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.luggage_outlined,
                      size: 65,
                      color: AppTheme.blueAccentColor,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No trips yet!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('Create your first travel plan.'),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.trips.length,
                itemBuilder: (context, index) {
                  return _tripCard(state.trips[index], index);
                },
              ),
            );
          }

          if (state is TripError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 45),
                  const SizedBox(height: 12),
                  Text(state.message),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refresh,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.blueAccentColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          return const Center(child: Text('Your trips will appear here.'));
        },
      ),
      bottomNavigationBar: widget.showBottomNavigationBar
          ? TripMateBottomNav(
              currentIndex: 2,
              onTap: (index) {
                if (index == 0) {
                  context.go('/home');
                } else if (index == 3) {
                  context.push('/profile', extra: true);
                } else if (index == 1) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Explore will be available in a future phase.',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            )
          : null,
    );
  }
}
