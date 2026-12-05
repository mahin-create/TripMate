import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/itinerary_model.dart';
import '../../data/models/trip_model.dart';
import '../../data/repositories/trip_repository.dart';
import '../../data/services/itinerary_api_service.dart';
import '../../domain/entities/trip_draft.dart';
import 'itinerary_event.dart';
import 'itinerary_state.dart';

class ItineraryBloc extends Bloc<ItineraryEvent, ItineraryState> {
  final ItineraryApiService apiService;
  final TripRepository repository;

  ItineraryBloc({required this.apiService, required this.repository})
    : super(const ItineraryState()) {
    on<GenerateDraftItineraryEvent>(_onGenerateDraft);
    on<GenerateUpdatedItineraryEvent>(_onGenerateUpdated);
    on<LoadSavedItineraryEvent>(_onLoadSaved);
    on<RegenerateItineraryDayEvent>(_onRegenerateDay);
    on<RegenerateItineraryActivityEvent>(_onRegenerateActivity);
    on<SaveUpdatedItineraryEvent>(_onSaveUpdated);
  }

  Future<void> _onGenerateDraft(
    GenerateDraftItineraryEvent event,
    Emitter<ItineraryState> emit,
  ) async {
    await _generate(_draftData(event.trip), emit);
  }

  Future<void> _onGenerateUpdated(
    GenerateUpdatedItineraryEvent event,
    Emitter<ItineraryState> emit,
  ) async {
    await _generate(_tripData(event.trip), emit);
  }

  Future<void> _generate(
    Map<String, dynamic> tripData,
    Emitter<ItineraryState> emit,
  ) async {
    emit(const ItineraryState(status: ItineraryStatus.loading));

    try {
      final itinerary = await apiService.generateItinerary(tripData);
      emit(
        ItineraryState(status: ItineraryStatus.loaded, itinerary: itinerary),
      );
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onLoadSaved(
    LoadSavedItineraryEvent event,
    Emitter<ItineraryState> emit,
  ) async {
    emit(const ItineraryState(status: ItineraryStatus.loading));

    try {
      final json = await repository.getSavedItinerary(event.tripId);
      emit(
        ItineraryState(
          status: ItineraryStatus.loaded,
          itinerary: ItineraryModel.fromJson(json),
        ),
      );
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onRegenerateDay(
    RegenerateItineraryDayEvent event,
    Emitter<ItineraryState> emit,
  ) async {
    emit(const ItineraryState(status: ItineraryStatus.regeneratingDay));

    try {
      final day = await apiService.regenerateDay({
        ..._tripPreferences(event.trip),
        'date': event.day.date,
        'day': event.day.day,
        'feedback': event.feedback,
      });

      emit(
        ItineraryState(
          status: ItineraryStatus.dayRegenerated,
          regeneratedDay: day,
        ),
      );
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onRegenerateActivity(
    RegenerateItineraryActivityEvent event,
    Emitter<ItineraryState> emit,
  ) async {
    emit(const ItineraryState(status: ItineraryStatus.regeneratingActivity));

    try {
      final activity = await apiService.regenerateActivity({
        ..._tripPreferences(event.trip),
        'date': event.day.date,
        'day': event.day.day,
        'period': event.period,
        'activity_index': event.activityIndex,
        'current_activity': event.activity.toJson(),
        'feedback': event.feedback,
      });

      emit(
        ItineraryState(
          status: ItineraryStatus.activityRegenerated,
          regeneratedActivity: activity,
        ),
      );
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onSaveUpdated(
    SaveUpdatedItineraryEvent event,
    Emitter<ItineraryState> emit,
  ) async {
    emit(
      ItineraryState(
        status: ItineraryStatus.saving,
        itinerary: event.itinerary,
        regeneratedDay: state.regeneratedDay,
        regeneratedActivity: state.regeneratedActivity,
      ),
    );

    try {
      await repository.updateTripWithItinerary(
        trip: event.trip,
        itinerary: event.itinerary.toJson(),
      );

      emit(const ItineraryState(status: ItineraryStatus.saved));
    } catch (error) {
      emit(
        ItineraryState(
          status: ItineraryStatus.saveFailure,
          itinerary: event.itinerary,
          regeneratedDay: state.regeneratedDay,
          regeneratedActivity: state.regeneratedActivity,
          errorMessage: error.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  ItineraryState _failure(Object error) {
    return ItineraryState(
      status: ItineraryStatus.failure,
      errorMessage: error.toString().replaceFirst('Exception: ', ''),
    );
  }

  Map<String, dynamic> _draftData(TripDraft trip) => {
    'starting_location': trip.startingLocation,
    'destination': trip.destination,
    'start_date': _date(trip.startDate),
    'end_date': _date(trip.endDate),
    'travellers': trip.travellers,
    'budget': trip.budget,
    'transport': trip.transport,
    'accommodation': trip.accommodation,
    'travel_type': trip.travelType,
    'interests': trip.interests,
  };

  Map<String, dynamic> _tripData(TripModel trip) => {
    ..._tripPreferences(trip),
    'start_date': _date(trip.startDate),
    'end_date': _date(trip.endDate),
  };

  Map<String, dynamic> _tripPreferences(TripModel trip) => {
    'starting_location': trip.startingLocation,
    'destination': trip.destination,
    'travellers': trip.travellers,
    'budget': trip.budget,
    'transport': trip.transport,
    'accommodation': trip.accommodation,
    'travel_type': trip.travelType,
    'interests': trip.interests,
  };

  String _date(DateTime date) => date.toIso8601String().split('T').first;
}
