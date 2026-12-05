import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tripmate/core/theme/app_theme.dart';

import '../../data/models/trip_model.dart';
import '../../data/models/itinerary_model.dart';
import '../bloc/itinerary_bloc.dart';
import '../bloc/itinerary_event.dart';
import '../bloc/itinerary_state.dart';

class RegenerateDayPreviewScreen extends StatefulWidget {
  final TripModel trip;
  final ItineraryModel originalItinerary;
  final ItineraryDay selectedDay;

  const RegenerateDayPreviewScreen({
    super.key,
    required this.trip,
    required this.originalItinerary,
    required this.selectedDay,
  });

  @override
  State<RegenerateDayPreviewScreen> createState() =>
      _RegenerateDayPreviewScreenState();
}

class _RegenerateDayPreviewScreenState
    extends State<RegenerateDayPreviewScreen> {
  final TextEditingController _feedbackController = TextEditingController();

  void _regenerate({String feedback = ''}) {
    context.read<ItineraryBloc>().add(
      RegenerateItineraryDayEvent(
        trip: widget.trip,
        day: widget.selectedDay,
        feedback: feedback,
      ),
    );
  }

  void _acceptAndSave() {
    final regeneratedDay = context.read<ItineraryBloc>().state.regeneratedDay;
    if (regeneratedDay == null) return;

    final original = widget.originalItinerary;
    final updatedDays = original.days.map((day) {
      return day.day == widget.selectedDay.day ? regeneratedDay : day;
    }).toList();

    final updatedTotal = updatedDays.fold<double>(
      0,
      (total, day) => total + day.estimatedDailyCost,
    );

    final updatedItinerary = ItineraryModel(
      destination: original.destination,
      tripSummary: original.tripSummary,
      totalEstimatedCost: updatedTotal,
      budgetNote: original.budgetNote,
      travelTips: original.travelTips,
      days: updatedDays,
    );

    context.read<ItineraryBloc>().add(
      SaveUpdatedItineraryEvent(trip: widget.trip, itinerary: updatedItinerary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ItineraryBloc>().state;
    final loading = state.status == ItineraryStatus.regeneratingDay;
    final saving = state.status == ItineraryStatus.saving;
    final error = state.status == ItineraryStatus.failure
        ? state.errorMessage
        : null;

    return BlocListener<ItineraryBloc, ItineraryState>(
      listener: (context, state) {
        if (state.status == ItineraryStatus.saved) {
          Navigator.pop(context, true);
        } else if (state.status == ItineraryStatus.saveFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Unable to save regenerated day: ${state.errorMessage}',
              ),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Regenerate Day ${widget.selectedDay.day}')),
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (loading)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Generating a fresh day itinerary...'),
                  ],
                ),
              )
            else if (error != null)
              _buildError(error)
            else
              _buildPreview(state.regeneratedDay, saving),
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

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            const Text(
              'Unable to regenerate this day.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  _regenerate(feedback: _feedbackController.text.trim()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.purpleAccentColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(ItineraryDay? day, bool saving) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFFEAF0FC),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tune_rounded, color: AppTheme.blueAccentColor),
                    SizedBox(width: 8),
                    Text(
                      'Customize Your Day',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Tell AI what you would like to change.'),
                const SizedBox(height: 12),
                TextField(
                  controller: _feedbackController,
                  maxLines: 3,
                  enabled: !saving,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText:
                        'Example: More nature, less travel, budget-friendly...',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: saving
                        ? null
                        : () => _regenerate(
                            feedback: _feedbackController.text.trim(),
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.blueAccentColor,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(
                      day == null
                          ? 'Generate Itinerary'
                          : 'Regenerate with Preferences',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _suggestionChip('More nature', saving),
                    _suggestionChip('Less travel', saving),
                    _suggestionChip('Budget-friendly', saving),
                    _suggestionChip('Adventure activities', saving),
                    _suggestionChip('Avoid crowds', saving),
                  ],
                ),
              ],
            ),
          ),
        ),

        if (day != null) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: AppTheme.orangeAccentColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Day ${day.day} • ${day.date}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(day.title),
          const SizedBox(height: 16),

          _buildPeriod('Morning', day.morning),
          _buildPeriod('Afternoon', day.afternoon),
          _buildPeriod('Evening', day.evening),

          const Divider(),

          Text(
            'Estimated daily cost: '
            '₹${day.estimatedDailyCost.toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 24),

          ElevatedButton.icon(
            onPressed: saving ? null : _acceptAndSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.purpleAccentColor,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.check),
            label: Text(saving ? 'Saving...' : 'Accept & Save'),
          ),

          const SizedBox(height: 8),

          OutlinedButton(
            onPressed: saving ? null : () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),

          const SizedBox(height: 12),

          const Text(
            'Only this day will be replaced. '
            'Other itinerary days will remain unchanged.',
            textAlign: TextAlign.center,
          ),
        ] else ...[
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Enter your preferences and generate your day.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }

  Widget _suggestionChip(String suggestion, bool saving) {
    return ActionChip(
      label: Text(suggestion),
      onPressed: saving
          ? null
          : () {
              _feedbackController.text = suggestion;
            },
    );
  }

  Widget _buildPeriod(String title, List<ItineraryActivity> activities) {
    final accent = switch (title) {
      'Morning' => AppTheme.amberAccentColor,
      'Afternoon' => AppTheme.orangeAccentColor,
      _ => AppTheme.purpleAccentColor,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.schedule_rounded, color: accent),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(color: accent, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        ...activities.map(
          (activity) => Card(
            color: accent.withValues(alpha: 0.08),
            margin: const EdgeInsets.only(top: 6),
            child: ListTile(
              leading: Icon(Icons.place_outlined, color: accent),
              title: Text(activity.title),
              subtitle: Text('${activity.time}\n${activity.description}'),
              isThreeLine: true,
              trailing: Text(
                '₹${activity.estimatedCost.toStringAsFixed(0)}',
                style: TextStyle(color: accent, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }
}
