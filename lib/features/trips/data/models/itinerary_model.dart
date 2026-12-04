class ItineraryActivity {
  final String time;
  final String title;
  final String description;
  final double estimatedCost;
  final String? imageUrl;

  const ItineraryActivity({
    required this.time,
    required this.title,
    required this.description,
    required this.estimatedCost,
    this.imageUrl,
  });

  factory ItineraryActivity.fromJson(Map<String, dynamic> json) {
    return ItineraryActivity(
      time: json['time'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      estimatedCost: (json['estimated_cost'] as num?)?.toDouble() ?? 0,
      imageUrl: json['image_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'title': title,
      'description': description,
      'estimated_cost': estimatedCost,
      'image_url': imageUrl,
    };
  }
}

class ItineraryDay {
  final int day;
  final String date;
  final String title;
  final List<ItineraryActivity> morning;
  final List<ItineraryActivity> afternoon;
  final List<ItineraryActivity> evening;
  final double estimatedDailyCost;

  const ItineraryDay({
    required this.day,
    required this.date,
    required this.title,
    required this.morning,
    required this.afternoon,
    required this.evening,
    required this.estimatedDailyCost,
  });

  factory ItineraryDay.fromJson(Map<String, dynamic> json) {
    List<ItineraryActivity> activities(dynamic value) {
      return (value as List? ?? [])
          .map(
            (item) =>
                ItineraryActivity.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }

    return ItineraryDay(
      day: json['day'] ?? 0,
      date: json['date'] ?? '',
      title: json['title'] ?? '',
      morning: activities(json['morning']),
      afternoon: activities(json['afternoon']),
      evening: activities(json['evening']),
      estimatedDailyCost:
          (json['estimated_daily_cost'] as num?)?.toDouble() ?? 0,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'date': date,
      'title': title,
      'morning': morning.map((activity) => activity.toJson()).toList(),
      'afternoon': afternoon.map((activity) => activity.toJson()).toList(),
      'evening': evening.map((activity) => activity.toJson()).toList(),
      'estimated_daily_cost': estimatedDailyCost,
    };
  }
}

class ItineraryModel {
  final String destination;
  final String tripSummary;
  final double totalEstimatedCost;
  final String budgetNote;
  final List<String> travelTips;
  final List<ItineraryDay> days;

  const ItineraryModel({
    required this.destination,
    required this.tripSummary,
    required this.totalEstimatedCost,
    required this.budgetNote,
    required this.travelTips,
    required this.days,
  });

  factory ItineraryModel.fromJson(Map<String, dynamic> json) {
    return ItineraryModel(
      destination: json['destination'] ?? '',
      tripSummary: json['trip_summary'] ?? '',
      totalEstimatedCost:
          (json['total_estimated_cost'] as num?)?.toDouble() ?? 0,
      budgetNote: json['budget_note'] ?? '',
      travelTips: List<String>.from(json['travel_tips'] ?? []),
      days: (json['days'] as List? ?? [])
          .map((item) => ItineraryDay.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'destination': destination,
      'trip_summary': tripSummary,
      'total_estimated_cost': totalEstimatedCost,
      'budget_note': budgetNote,
      'travel_tips': travelTips,
      'days': days.map((day) => day.toJson()).toList(),
    };
  }
}
