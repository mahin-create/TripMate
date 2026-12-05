import 'package:equatable/equatable.dart';

import '../../data/models/explore_destination.dart';

enum ExploreStatus { initial, loading, loaded, failure }

class ExploreState extends Equatable {
  final ExploreStatus status;
  final List<ExploreDestination> destinations;
  final String? errorMessage;

  const ExploreState({
    this.status = ExploreStatus.initial,
    this.destinations = const [],
    this.errorMessage,
  });

  @override
  List<Object?> get props => [status, destinations, errorMessage];
}
