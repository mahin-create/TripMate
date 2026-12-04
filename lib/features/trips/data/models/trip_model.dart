import '../../domain/entities/trip_draft.dart';

class TripModel {
  final String id;
  final String userId;
  final String startingLocation;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final int travellers;
  final double budget;
  final String transport;
  final String accommodation;
  final String travelType;
  final List<String> interests;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TripModel({
    required this.id,
    required this.userId,
    required this.startingLocation,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.travellers,
    required this.budget,
    required this.transport,
    required this.accommodation,
    required this.travelType,
    required this.interests,
    this.createdAt,
    this.updatedAt,
  });

  TripModel copyWith({
    String? startingLocation,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    int? travellers,
    double? budget,
    String? transport,
    String? accommodation,
    String? travelType,
    List<String>? interests,
  }) {
    return TripModel(
      id: id,
      userId: userId,
      startingLocation: startingLocation ?? this.startingLocation,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      travellers: travellers ?? this.travellers,
      budget: budget ?? this.budget,
      transport: transport ?? this.transport,
      accommodation: accommodation ?? this.accommodation,
      travelType: travelType ?? this.travelType,
      interests: interests ?? this.interests,
    );
  }

  factory TripModel.fromMap(Map<String, dynamic> map) {
    return TripModel(
      id: map['id'].toString(),
      userId: map['user_id'].toString(),
      startingLocation: map['starting_location'] as String,
      destination: map['destination'] as String,
      startDate: DateTime.parse(map['start_date'].toString()),
      endDate: DateTime.parse(map['end_date'].toString()),
      travellers: (map['travellers'] as num).toInt(),
      budget: (map['budget'] as num).toDouble(),
      transport: map['transport'] as String,
      accommodation: map['accommodation'] as String,
      travelType: map['travel_type'] as String,
      interests: List<String>.from(map['interests'] ?? []),
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'].toString()),
      updatedAt: map['updated_at'] == null
          ? null
          : DateTime.parse(map['updated_at'].toString()),
    );
  }

  factory TripModel.fromDraft({
    required TripDraft draft,
    required String userId,
  }) {
    return TripModel(
      id: '',
      userId: userId,
      startingLocation: draft.startingLocation,
      destination: draft.destination,
      startDate: draft.startDate,
      endDate: draft.endDate,
      travellers: draft.travellers,
      budget: draft.budget,
      transport: draft.transport,
      accommodation: draft.accommodation,
      travelType: draft.travelType,
      interests: List<String>.from(draft.interests),
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'user_id': userId,
      'starting_location': startingLocation,
      'destination': destination,
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'travellers': travellers,
      'budget': budget,
      'transport': transport,
      'accommodation': accommodation,
      'travel_type': travelType,
      'interests': interests,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'starting_location': startingLocation,
      'destination': destination,
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'travellers': travellers,
      'budget': budget,
      'transport': transport,
      'accommodation': accommodation,
      'travel_type': travelType,
      'interests': interests,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }
}
