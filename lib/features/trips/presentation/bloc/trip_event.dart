import 'package:equatable/equatable.dart';

import '../../domain/entities/trip_draft.dart';

abstract class TripEvent extends Equatable {
  const TripEvent();

  @override
  List<Object?> get props => [];
}

class SaveTripWithItineraryEvent extends TripEvent {
  final TripDraft trip;
  final Map<String, dynamic> itinerary;

  const SaveTripWithItineraryEvent({
    required this.trip,
    required this.itinerary,
  });

  @override
  List<Object?> get props => [trip, itinerary];
}

class FetchTripsEvent extends TripEvent {
  const FetchTripsEvent();
}

class DeleteTripEvent extends TripEvent {
  final String tripId;

  const DeleteTripEvent(this.tripId);

  @override
  List<Object?> get props => [tripId];
}
