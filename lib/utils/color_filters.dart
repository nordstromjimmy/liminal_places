List<double> saturationMatrix(double s) {
  const r = 0.2126, g = 0.7152, b = 0.0722;
  final ir = (1 - s) * r;
  final ig = (1 - s) * g;
  final ib = (1 - s) * b;

  return [
    ir + s,
    ig,
    ib,
    0,
    0,
    ir,
    ig + s,
    ib,
    0,
    0,
    ir,
    ig,
    ib + s,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
}
