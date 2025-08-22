class MeterReading {
  final int? id;
  final DateTime date;
  final double reading;
  final double? cost;
  final String? notes;
  final bool isPhotoReading;

  MeterReading({
    this.id,
    required this.date,
    required this.reading,
    this.cost,
    this.notes,
    this.isPhotoReading = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.millisecondsSinceEpoch,
      'reading': reading,
      'cost': cost,
      'notes': notes,
      'isPhotoReading': isPhotoReading ? 1 : 0,
    };
  }

  factory MeterReading.fromMap(Map<String, dynamic> map) {
    return MeterReading(
      id: map['id'],
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      reading: map['reading'],
      cost: map['cost'],
      notes: map['notes'],
      isPhotoReading: map['isPhotoReading'] == 1,
    );
  }

  MeterReading copyWith({
    int? id,
    DateTime? date,
    double? reading,
    double? cost,
    String? notes,
    bool? isPhotoReading,
  }) {
    return MeterReading(
      id: id ?? this.id,
      date: date ?? this.date,
      reading: reading ?? this.reading,
      cost: cost ?? this.cost,
      notes: notes ?? this.notes,
      isPhotoReading: isPhotoReading ?? this.isPhotoReading,
    );
  }
}
