class RunRecord {
  final String date;
  final double distanceM, durationMin;

  const RunRecord(
      {required this.date, required this.distanceM, required this.durationMin});

  factory RunRecord.fromJson(Map<String, dynamic> json) => RunRecord(
        date: json['date'] as String,
        distanceM: (json['distanceM'] as num).toDouble(),
        durationMin: (json['durationMin'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'date': date,
        'distanceM': distanceM,
        'durationMin': durationMin,
      };
}
