import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/trip_model.dart';
import '../../data/repositories/trip_repository.dart';
import 'trip_event.dart';
import 'trip_state.dart';

class TripBloc extends Bloc<TripEvent, TripState> {
  final TripRepository repository;

  TripBloc(this.repository) : super(const TripInitial()) {
    on<CreateTripEvent>(_onCreateTrip);
    on<FetchTripsEvent>(_onFetchTrips);
    on<FetchSingleTripEvent>(_onFetchSingleTrip);
    on<UpdateTripEvent>(_onUpdateTrip);
    on<DeleteTripEvent>(_onDeleteTrip);
  }

  Future<void> _onCreateTrip(
    CreateTripEvent event,
    Emitter<TripState> emit,
  ) async {
    try {
      emit(const TripLoading());

      final userId = repository.supabase.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Please log in first.');
      }

      final trip = TripModel.fromDraft(draft: event.trip, userId: userId);

      await repository.createTrip(trip);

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

  Future<void> _onFetchSingleTrip(
    FetchSingleTripEvent event,
    Emitter<TripState> emit,
  ) async {
    try {
      emit(const TripLoading());

      final trip = await repository.getTripById(event.tripId);

      emit(SingleTripLoaded(trip));
    } catch (e) {
      emit(TripError(_errorMessage(e)));
    }
  }

  Future<void> _onUpdateTrip(
    UpdateTripEvent event,
    Emitter<TripState> emit,
  ) async {
    try {
      emit(const TripUpdating());

      await repository.updateTrip(event.trip);

      emit(const TripUpdateSuccess('Your trip has been updated successfully!'));
    } catch (e) {
      emit(TripUpdateError(_errorMessage(e)));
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
