bool isPriceOutdated(
  DateTime? recordedAt, {
  required int freshnessDays,
  DateTime? now,
}) {
  if (recordedAt == null || freshnessDays <= 0) return false;

  final current = (now ?? DateTime.now()).toLocal();
  final observed = recordedAt.toLocal();
  final currentDay = DateTime(current.year, current.month, current.day);
  final observedDay = DateTime(observed.year, observed.month, observed.day);
  return currentDay.difference(observedDay).inDays >= freshnessDays;
}
