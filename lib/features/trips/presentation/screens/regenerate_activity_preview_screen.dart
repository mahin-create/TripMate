import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tripmate/core/theme/app_theme.dart';

import '../../data/models/trip_model.dart';
import '../../data/models/itinerary_model.dart';
import '../../data/repositories/trip_repository.dart';
import '../../data/services/itinerary_api_service.dart';

class RegenerateActivityPreviewScreen extends StatefulWidget {
  final TripModel trip;
  final ItineraryModel originalItinerary;
  final ItineraryDay selectedDay;
  final String period;
  final int activityIndex;
  final ItineraryActivity selectedActivity;

  const RegenerateActivityPreviewScreen({
    super.key,
    required this.trip,
    required this.originalItinerary,
    required this.selectedDay,
    required this.period,
    required this.activityIndex,
    required this.selectedActivity,
  });

  @override
  State<RegenerateActivityPreviewScreen> createState() =>
      _RegenerateActivityPreviewScreenState();
}

class _RegenerateActivityPreviewScreenState
    extends State<RegenerateActivityPreviewScreen> {
  final ItineraryApiService _apiService = ItineraryApiService();
  final TextEditingController _feedbackController = TextEditingController();

  ItineraryActivity? _replacementActivity;

  bool _loading = false;
  bool _saving = false;
  String? _error;

  Future<void> _regenerate() async {
    setState(() {
      _loading = true;
      _error = null;
      _replacementActivity = null;
    });

    try {
      final result = await _apiService.regenerateActivity({
        'starting_location': widget.trip.startingLocation,
        'destination': widget.trip.destination,
        'date': widget.selectedDay.date,
        'day': widget.selectedDay.day,
        'period': widget.period,
        'activity_index': widget.activityIndex,
        'travellers': widget.trip.travellers,
        'budget': widget.trip.budget,
        'transport': widget.trip.transport,
        'accommodation': widget.trip.accommodation,
        'travel_type': widget.trip.travelType,
        'interests': widget.trip.interests,
        'current_activity': widget.selectedActivity.toJson(),
        'feedback': _feedbackController.text.trim(),
      });

      if (!mounted) return;

      setState(() {
        _replacementActivity = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Unable to regenerate activity. Please try again.';
        _loading = false;
      });
    }
  }

  Future<void> _acceptAndSave() async {
    final replacement = _replacementActivity;

    if (replacement == null) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    // Keep the remaining existing try/catch code below.

    try {
      final oldDay = widget.selectedDay;

      final morning = List<ItineraryActivity>.from(oldDay.morning);
      final afternoon = List<ItineraryActivity>.from(oldDay.afternoon);
      final evening = List<ItineraryActivity>.from(oldDay.evening);

      switch (widget.period) {
        case 'morning':
          morning[widget.activityIndex] = replacement;
          break;
        case 'afternoon':
          afternoon[widget.activityIndex] = replacement;
          break;
        case 'evening':
          evening[widget.activityIndex] = replacement;
          break;
        default:
          throw Exception('Invalid activity period');
      }

      final activityCostDifference =
          replacement.estimatedCost - widget.selectedActivity.estimatedCost;

      final updatedDay = ItineraryDay(
        day: oldDay.day,
        date: oldDay.date,
        title: oldDay.title,
        morning: morning,
        afternoon: afternoon,
        evening: evening,
        estimatedDailyCost: oldDay.estimatedDailyCost + activityCostDifference,
      );

      final updatedDays = widget.originalItinerary.days.map((day) {
        return day.day == oldDay.day ? updatedDay : day;
      }).toList();

      final updatedTotalCost = updatedDays.fold<double>(
        0,
        (total, day) => total + day.estimatedDailyCost,
      );

      final updatedItinerary = ItineraryModel(
        destination: widget.originalItinerary.destination,
        tripSummary: widget.originalItinerary.tripSummary,
        totalEstimatedCost: updatedTotalCost,
        budgetNote: widget.originalItinerary.budgetNote,
        travelTips: widget.originalItinerary.travelTips,
        days: updatedDays,
      );

      final repository = TripRepository(Supabase.instance.client);

      await repository.updateTripWithItinerary(
        trip: widget.trip,
        itinerary: updatedItinerary.toJson(),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Unable to save activity. Please try again.';
        _saving = false;
      });
    }
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Regenerate Activity')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    color: AppTheme.blueAccentColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Current Activity',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                color: const Color(0xFFEAF0FC),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.place_outlined,
                      color: AppTheme.blueAccentColor,
                    ),
                  ),
                  title: Text(widget.selectedActivity.title),
                  subtitle: Text(
                    '${widget.selectedActivity.time}\n'
                    '${widget.selectedActivity.description}',
                  ),
                  isThreeLine: true,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _feedbackController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'What would you prefer?',
                  hintText: 'Example: Suggest a relaxing outdoor activity',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loading || _saving ? null : _regenerate,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.blueAccentColor,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.auto_awesome),
                label: Text(
                  _loading ? 'Generating...' : 'Generate Replacement',
                ),
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
              if (_replacementActivity != null) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppTheme.purpleAccentColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Replacement Preview',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  color: const Color(0xFFF2EDFB),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _replacementActivity!.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(_replacementActivity!.time),
                        const SizedBox(height: 8),
                        Text(_replacementActivity!.description),
                        const SizedBox(height: 12),
                        Text(
                          'Estimated cost: ₹'
                          '${_replacementActivity!.estimatedCost.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _saving ? null : _acceptAndSave,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.purpleAccentColor,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.check),
                  label: Text(_saving ? 'Saving...' : 'Accept and Save'),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
          if (_saving)
            const Positioned.fill(
              child: ColoredBox(
                color: Colors.black26,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}
