class TripDraft {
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

  const TripDraft({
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
  });
}
