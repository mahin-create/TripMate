import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/services/explore_service.dart';
import 'explore_event.dart';
import 'explore_state.dart';

class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final ExploreService service;

  ExploreBloc(this.service) : super(const ExploreState()) {
    on<SearchDestinationsEvent>(_onSearchDestinations);
  }

  Future<void> _onSearchDestinations(
    SearchDestinationsEvent event,
    Emitter<ExploreState> emit,
  ) async {
    emit(const ExploreState(status: ExploreStatus.loading));

    try {
      final destinations = await service.searchDestinations(event.prompt);

      emit(
        ExploreState(status: ExploreStatus.loaded, destinations: destinations),
      );
    } catch (error) {
      emit(
        ExploreState(
          status: ExploreStatus.failure,
          errorMessage: error.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }
}
