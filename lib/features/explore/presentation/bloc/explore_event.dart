import 'package:equatable/equatable.dart';

abstract class ExploreEvent extends Equatable {
  const ExploreEvent();

  @override
  List<Object?> get props => [];
}

class SearchDestinationsEvent extends ExploreEvent {
  final String prompt;

  const SearchDestinationsEvent(this.prompt);

  @override
  List<Object?> get props => [prompt];
}
