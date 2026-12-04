import 'package:equatable/equatable.dart';

import '../../data/models/trip_model.dart';
import '../../domain/entities/trip_draft.dart';

abstract class TripEvent extends Equatable {
  const TripEvent();

  @override
  List<Object?> get props => [];
}

class CreateTripEvent extends TripEvent {
  final TripDraft trip;

  const CreateTripEvent(this.trip);

  @override
  List<Object?> get props => [trip];
}

class FetchTripsEvent extends TripEvent {
  const FetchTripsEvent();
}

class FetchSingleTripEvent extends TripEvent {
  final String tripId;

  const FetchSingleTripEvent(this.tripId);

  @override
  List<Object?> get props => [tripId];
}

class UpdateTripEvent extends TripEvent {
  final TripModel trip;

  const UpdateTripEvent(this.trip);

  @override
  List<Object?> get props => [trip];
}

class DeleteTripEvent extends TripEvent {
  final String tripId;

  const DeleteTripEvent(this.tripId);

  @override
  List<Object?> get props => [tripId];
}
