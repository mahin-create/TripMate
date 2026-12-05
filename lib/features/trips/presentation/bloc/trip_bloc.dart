import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/trip_repository.dart';
import 'trip_event.dart';
import 'trip_state.dart';

class TripBloc extends Bloc<TripEvent, TripState> {
  final TripRepository repository;

  TripBloc(this.repository) : super(const TripInitial()) {
    on<SaveTripWithItineraryEvent>(_onSaveTripWithItinerary);
    on<FetchTripsEvent>(_onFetchTrips);
    on<DeleteTripEvent>(_onDeleteTrip);
  }

  Future<void> _onSaveTripWithItinerary(
    SaveTripWithItineraryEvent event,
    Emitter<TripState> emit,
  ) async {
    try {
      emit(const TripLoading());

      await repository.saveTripWithItinerary(
        draft: event.trip,
        itinerary: event.itinerary,
      );

      emit(
        const TripOperationSuccess('Your trip has been saved successfully!'),
      );
    } catch (e) {
      emit(TripError(_errorMessage(e)));
    }
  }

  Future<void> _onFetchTrips(
    FetchTripsEvent event,
    Emitter<TripState> emit,
  ) async {
    try {
      emit(const TripLoading());

      final trips = await repository.getMyTrips();

      emit(TripsLoaded(trips));
    } catch (e) {
      emit(TripError(_errorMessage(e)));
    }
  }

  Future<void> _onDeleteTrip(
    DeleteTripEvent event,
    Emitter<TripState> emit,
  ) async {
    try {
      emit(const TripLoading());

      await repository.deleteTrip(event.tripId);

      emit(
        const TripOperationSuccess('Your trip has been deleted successfully!'),
      );
    } catch (e) {
      emit(TripError(_errorMessage(e)));
    }
  }

  String _errorMessage(Object error) {
    final message = error.toString();

    return message.startsWith('Exception: ')
        ? message.substring('Exception: '.length)
        : message;
  }
}
