import 'package:equatable/equatable.dart';

import '../../data/models/itinerary_model.dart';
import '../../data/models/trip_model.dart';
import '../../domain/entities/trip_draft.dart';

abstract class ItineraryEvent extends Equatable {
  const ItineraryEvent();

  @override
  List<Object?> get props => [];
}

class GenerateDraftItineraryEvent extends ItineraryEvent {
  final TripDraft trip;

  const GenerateDraftItineraryEvent(this.trip);

  @override
  List<Object?> get props => [trip];
}

class GenerateUpdatedItineraryEvent extends ItineraryEvent {
  final TripModel trip;

  const GenerateUpdatedItineraryEvent(this.trip);

  @override
  List<Object?> get props => [trip];
}

class LoadSavedItineraryEvent extends ItineraryEvent {
  final String tripId;

  const LoadSavedItineraryEvent(this.tripId);

  @override
  List<Object?> get props => [tripId];
}

class RegenerateItineraryDayEvent extends ItineraryEvent {
  final TripModel trip;
  final ItineraryDay day;
  final String feedback;

  const RegenerateItineraryDayEvent({
    required this.trip,
    required this.day,
    required this.feedback,
  });

  @override
  List<Object?> get props => [trip, day, feedback];
}

class RegenerateItineraryActivityEvent extends ItineraryEvent {
  final TripModel trip;
  final ItineraryDay day;
  final String period;
  final int activityIndex;
  final ItineraryActivity activity;
  final String feedback;

  const RegenerateItineraryActivityEvent({
    required this.trip,
    required this.day,
    required this.period,
    required this.activityIndex,
    required this.activity,
    required this.feedback,
  });

  @override
  List<Object?> get props => [
    trip,
    day,
    period,
    activityIndex,
    activity,
    feedback,
  ];
}

class SaveUpdatedItineraryEvent extends ItineraryEvent {
  final TripModel trip;
  final ItineraryModel itinerary;

  const SaveUpdatedItineraryEvent({
    required this.trip,
    required this.itinerary,
  });

  @override
  List<Object?> get props => [trip, itinerary];
}
