import 'package:equatable/equatable.dart';

import '../../data/models/itinerary_model.dart';

enum ItineraryStatus {
  initial,
  loading,
  loaded,
  regeneratingDay,
  dayRegenerated,
  regeneratingActivity,
  activityRegenerated,
  saving,
  saved,
  saveFailure,
  failure,
}

class ItineraryState extends Equatable {
  final ItineraryStatus status;
  final ItineraryModel? itinerary;
  final ItineraryDay? regeneratedDay;
  final ItineraryActivity? regeneratedActivity;
  final String? errorMessage;

  const ItineraryState({
    this.status = ItineraryStatus.initial,
    this.itinerary,
    this.regeneratedDay,
    this.regeneratedActivity,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [
    status,
    itinerary,
    regeneratedDay,
    regeneratedActivity,
    errorMessage,
  ];
}
