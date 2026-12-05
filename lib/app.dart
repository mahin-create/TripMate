import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tripmate/core/router/app_router.dart';

import 'core/theme/app_theme.dart';
import 'core/config/supabase_config.dart';

import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';

import 'features/explore/data/services/explore_service.dart';
import 'features/explore/presentation/bloc/explore_bloc.dart';
import 'features/trips/data/repositories/trip_repository.dart';
import 'features/trips/data/services/itinerary_api_service.dart';
import 'features/trips/presentation/bloc/itinerary_bloc.dart';
import 'features/trips/presentation/bloc/trip_bloc.dart';

class TripMateApp extends StatelessWidget {
  const TripMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) =>
              AuthBloc(AuthRepository(SupabaseConfig.client))
                ..add(const AuthCheckEvent()),
        ),

        BlocProvider<TripBloc>(
          create: (context) => TripBloc(TripRepository(SupabaseConfig.client)),
        ),
        BlocProvider<ItineraryBloc>(
          create: (context) => ItineraryBloc(
            apiService: ItineraryApiService(),
            repository: TripRepository(SupabaseConfig.client),
          ),
        ),
        BlocProvider<ExploreBloc>(
          create: (context) => ExploreBloc(ExploreService()),
        ),
      ],
      child: MaterialApp.router(
        title: 'TripMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
