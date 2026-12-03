import '../../core/json.dart';

enum TripStatus { upcoming, ongoing, past }

class Trip {
  const Trip({
    required this.id,
    required this.country,
    required this.startDate,
    required this.endDate,
    required this.budget,
    this.notes,
    required this.rating,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: read<String>(json, 'id'),
    country: read<String>(json, 'country'),
    startDate: DateTime.parse(read<String>(json, 'startDate')),
    endDate: DateTime.parse(read<String>(json, 'endDate')),
    budget: read<num>(json, 'budget').toDouble(),
    notes: read<String?>(json, 'notes'),
    rating: read<num>(json, 'rating').toInt(),
  );

  final String id;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String? notes;
  final int rating;

  int get nights => endDate.difference(startDate).inDays;

  TripStatus statusAt(DateTime now) {
    if (now.isBefore(startDate)) return TripStatus.upcoming;
    if (now.isAfter(endDate)) return TripStatus.past;
    return TripStatus.ongoing;
  }

  static String? endError(DateTime? start, DateTime? end) {
    if (end == null) return 'Pick a date';
    if (start != null && !end.isAfter(start)) {
      return 'Must be after the start date';
    }
    return null;
  }

  static String formatDate(DateTime d) => d.toIso8601String().substring(0, 10);

  Trip copyWith({
    String? id,
    String? country,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
  }) => Trip(
    id: id ?? this.id,
    country: country ?? this.country,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    notes: notes ?? this.notes,
    rating: rating ?? this.rating,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'country': country,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'notes': notes,
    'rating': rating,
  };

  @override
  bool operator ==(Object other) => other is Trip && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
