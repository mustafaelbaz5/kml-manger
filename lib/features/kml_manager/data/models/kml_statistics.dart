import 'package:equatable/equatable.dart';

class ProblemStat extends Equatable {
  final int count;
  final double percent;

  const ProblemStat({required this.count, required this.percent});

  factory ProblemStat.fromJson(final Map<String, dynamic> json) {
    return ProblemStat(
      count: json['count'] as int? ?? 0,
      percent: (json['percent'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  List<Object?> get props => [count, percent];
}

class KmlStatistics extends Equatable {
  final int total;
  final int okCount;
  final double okPercent;
  final Map<String, ProblemStat> problems;

  const KmlStatistics({
    required this.total,
    required this.okCount,
    required this.okPercent,
    required this.problems,
  });

  factory KmlStatistics.fromJson(final Map<String, dynamic> json) {
    final problemsJson =
        (json['problems'] as Map<String, dynamic>?) ?? const {};
    return KmlStatistics(
      total: json['total'] as int? ?? 0,
      okCount: json['ok_count'] as int? ?? 0,
      okPercent: (json['ok_percent'] as num?)?.toDouble() ?? 0,
      problems: problemsJson.map(
        (final key, final value) => MapEntry(
          key,
          ProblemStat.fromJson(value as Map<String, dynamic>),
        ),
      ),
    );
  }

  ProblemStat problemFor(final String key) =>
      problems[key] ?? const ProblemStat(count: 0, percent: 0);

  @override
  List<Object?> get props => [total, okCount, okPercent, problems];
}
