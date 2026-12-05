import 'package:equatable/equatable.dart';

import '../../data/models/trip_model.dart';

abstract class TripState extends Equatable {
  const TripState();

  @override
  List<Object?> get props => [];
}

class TripInitial extends TripState {
  const TripInitial();
}

class TripLoading extends TripState {
  const TripLoading();
}

class TripsLoaded extends TripState {
  final List<TripModel> trips;

  const TripsLoaded(this.trips);

  @override
  List<Object?> get props => [trips];
}

class TripOperationSuccess extends TripState {
  final String message;

  const TripOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class TripError extends TripState {
  final String message;

  const TripError(this.message);

  @override
  List<Object?> get props => [message];
}
