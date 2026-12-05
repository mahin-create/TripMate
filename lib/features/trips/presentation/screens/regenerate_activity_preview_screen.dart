import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tripmate/core/theme/app_theme.dart';

import '../../data/models/trip_model.dart';
import '../../data/models/itinerary_model.dart';
import '../bloc/itinerary_bloc.dart';
import '../bloc/itinerary_event.dart';
import '../bloc/itinerary_state.dart';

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
  final TextEditingController _feedbackController = TextEditingController();

  void _regenerate() {
    context.read<ItineraryBloc>().add(
      RegenerateItineraryActivityEvent(
        trip: widget.trip,
        day: widget.selectedDay,
        period: widget.period,
        activityIndex: widget.activityIndex,
        activity: widget.selectedActivity,
        feedback: _feedbackController.text.trim(),
      ),
    );
  }

  void _acceptAndSave() {
    final replacement = context.read<ItineraryBloc>().state.regeneratedActivity;
    if (replacement == null) return;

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

    context.read<ItineraryBloc>().add(
      SaveUpdatedItineraryEvent(trip: widget.trip, itinerary: updatedItinerary),
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ItineraryBloc>().state;
    final loading = state.status == ItineraryStatus.regeneratingActivity;
    final saving = state.status == ItineraryStatus.saving;
    final replacementActivity = state.regeneratedActivity;
    final error =
        state.status == ItineraryStatus.failure ||
            state.status == ItineraryStatus.saveFailure
        ? state.errorMessage
        : null;

    return BlocListener<ItineraryBloc, ItineraryState>(
      listener: (context, state) {
        if (state.status == ItineraryStatus.saved) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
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
                  onPressed: loading || saving ? null : _regenerate,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.blueAccentColor,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(
                    loading ? 'Generating...' : 'Generate Replacement',
                  ),
                ),
                const SizedBox(height: 16),
                if (loading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                if (replacementActivity != null) ...[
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
                            replacementActivity.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(replacementActivity.time),
                          const SizedBox(height: 8),
                          Text(replacementActivity.description),
                          const SizedBox(height: 12),
                          Text(
                            'Estimated cost: ₹'
                            '${replacementActivity.estimatedCost.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: saving ? null : _acceptAndSave,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.purpleAccentColor,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check),
                    label: Text(saving ? 'Saving...' : 'Accept and Save'),
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(error, style: const TextStyle(color: Colors.red)),
                ],
              ],
            ),
            if (saving)
              const Positioned.fill(
                child: ColoredBox(
                  color: Colors.black26,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
