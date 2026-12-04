import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tripmate/features/trips/domain/entities/trip_draft.dart';

import '../models/trip_model.dart';

class TripRepository {
  final SupabaseClient supabase;

  TripRepository(this.supabase);

  String get _userId {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to manage your trips.');
    }

    return user.id;
  }

  // CREATE TRIP
  Future<TripModel> createTrip(TripModel trip) async {
    final response = await supabase
        .from('trips')
        .insert(trip.toInsertMap())
        .select()
        .single();

    return TripModel.fromMap(response);
  }

  // GET ALL TRIPS OF LOGGED-IN USER
  Future<List<TripModel>> getMyTrips() async {
    final response = await supabase
        .from('trips')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);

    return (response as List).map((item) => TripModel.fromMap(item)).toList();
  }

  // GET SINGLE TRIP
  Future<TripModel> getTripById(String tripId) async {
    final response = await supabase
        .from('trips')
        .select()
        .eq('id', tripId)
        .eq('user_id', _userId)
        .single();

    return TripModel.fromMap(response);
  }

  // UPDATE TRIP
  Future<TripModel> updateTrip(TripModel trip) async {
    final response = await supabase
        .from('trips')
        .update(trip.toUpdateMap())
        .eq('id', trip.id)
        .eq('user_id', _userId)
        .select()
        .single();

    return TripModel.fromMap(response);
  }

  // DELETE TRIP
  Future<void> deleteTrip(String tripId) async {
    await supabase
        .from('trips')
        .delete()
        .eq('id', tripId)
        .eq('user_id', _userId);
  }

  // ATOMIC SAVE
  Future<String> saveTripWithItinerary({
    required TripDraft draft,
    required Map<String, dynamic> itinerary,
  }) async {
    final trip = TripModel.fromDraft(draft: draft, userId: _userId);

    final response = await supabase.rpc(
      'save_trip_with_itinerary',
      params: {'p_trip': trip.toInsertMap(), 'p_itinerary': itinerary},
    );

    return response.toString();
  }

  //  TO GET ITINERARY DETAILS
  Future<Map<String, dynamic>> getSavedItinerary(String tripId) async {
    final response = await supabase
        .from('trip_itineraries')
        .select('itinerary')
        .eq('trip_id', tripId)
        .eq('user_id', _userId)
        .single();

    return Map<String, dynamic>.from(response['itinerary']);
  }

  Future<void> updateTripWithItinerary({
    required TripModel trip,
    required Map<String, dynamic> itinerary,
  }) async {
    await supabase.rpc(
      'update_trip_with_itinerary',
      params: {
        'p_trip_id': trip.id,
        'p_trip': trip.toInsertMap(),
        'p_itinerary': itinerary,
      },
    );
  }
}
