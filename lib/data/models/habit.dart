class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.weekdays,
    required this.createdAt,
    this.archived = false,
    this.sortOrder = 0,
  });

  final String id;
  final String title;

  /// Weekdays where 1 = Monday ... 7 = Sunday (ISO). Empty or all seven = daily.
  final List<int> weekdays;
  final bool archived;
  final DateTime createdAt;
  final int sortOrder;

  bool get isDaily =>
      weekdays.isEmpty || (weekdays.length == 7 && {1, 2, 3, 4, 5, 6, 7}.every(weekdays.contains));

  bool isScheduledOn(DateTime date) {
    if (archived) return false;
    if (isDaily) return true;
    return weekdays.contains(date.weekday);
  }

  Habit copyWith({
    String? id,
    String? title,
    List<int>? weekdays,
    bool? archived,
    DateTime? createdAt,
    int? sortOrder,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      weekdays: weekdays ?? this.weekdays,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'weekdays': weekdays,
        'archived': archived,
        'createdAt': createdAt.toIso8601String(),
        'sortOrder': sortOrder,
      };

  factory Habit.fromJson(String id, Map<String, dynamic> json) {
    final weekdaysRaw = json['weekdays'];
    final weekdays = weekdaysRaw is List
        ? weekdaysRaw.map((e) => (e as num).toInt()).toList()
        : <int>[];
    return Habit(
      id: id,
      title: (json['title'] as String?) ?? 'Habit',
      weekdays: weekdays,
      archived: json['archived'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
