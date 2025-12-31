String formatRupiah(double amount) {
  // Format as Indonesian Rupiah: use dot as thousand separator and comma for decimals
  final isNegative = amount < 0;
  final absAmount = amount.abs();
  final intPart = absAmount.truncate();
  final frac = ((absAmount - intPart) * 100).round(); // two decimals

  String s = intPart.toString();
  String res = '';
  for (int i = s.length; i > 0; i -= 3) {
    int start = i - 3;
    if (start < 0) start = 0;
    final part = s.substring(start, i);
    res = res.isEmpty ? part : '$part.$res';
  }
  if (frac > 0) {
    final decimals = frac.toString().padLeft(2, '0');
    res = '$res,$decimals';
  }
  if (isNegative) res = '-$res';
  return 'Rp $res';
}
