const _couponMonthLabels = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatCouponDateTime(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return '';
  }

  final dateTime = DateTime.tryParse(trimmed);
  if (dateTime == null) {
    return trimmed;
  }

  final local = dateTime.isUtc ? dateTime.toLocal() : dateTime;
  final month = _couponMonthLabels[local.month - 1];
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour >= 12 ? 'PM' : 'AM';

  return '${local.day} $month ${local.year}, $hour:$minute $period';
}
