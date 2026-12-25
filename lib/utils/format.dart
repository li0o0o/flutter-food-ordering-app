String egp(double v) =>
    '${v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2)} EGP';
