class ExploreDestination {
  final String id;
  final String name;
  final String district;
  final String state;
  final String description;
  final List<String> destinationType;
  final List<String> attractions;
  final String bestTimeToVisit;
  final String recommendedDuration;
  final String estimatedBudget;
  final String mapsQuery;

  ExploreDestination({
    required this.id,
    required this.name,
    required this.district,
    required this.state,
    required this.description,
    required this.destinationType,
    required this.attractions,
    required this.bestTimeToVisit,
    required this.recommendedDuration,
    required this.estimatedBudget,
    required this.mapsQuery,
  });

  factory ExploreDestination.fromJson(Map<String, dynamic> json) {
    return ExploreDestination(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      district: json['district'] ?? '',
      state: json['state'] ?? '',
      description: json['description'] ?? '',
      destinationType: List<String>.from(json['destination_type'] ?? []),
      attractions: List<String>.from(json['attractions'] ?? []),
      bestTimeToVisit: json['best_time_to_visit'] ?? '',
      recommendedDuration: json['recommended_duration'] ?? '',
      estimatedBudget: json['estimated_budget'] ?? '',
      mapsQuery: json['maps_query'] ?? '',
    );
  }
}
