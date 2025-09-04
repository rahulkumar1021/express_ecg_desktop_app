class EcgMeasurements {
  final double hr;
  final double pr;
  final double st;
  final double rr;
  final double qt;
  final double qtc;
  final double qrs;
  final double pAxis;
  final double qrsAxis;
  final double tAxis;

  const EcgMeasurements({
    this.hr = 0.0,
    this.pr = 0.0,
    this.st = 0.0,
    this.rr = 0.0,
    this.qt = 0.0,
    this.qtc = 0.0,
    this.qrs = 0.0,
    this.pAxis = 0.0,
    this.qrsAxis = 0.0,
    this.tAxis = 0.0,
  });

  factory EcgMeasurements.fromMap(Map<String, dynamic> measurements) {
    return EcgMeasurements(
      hr: measurements['hr']?.toDouble() ?? 0.0,
      pr: measurements['pr']?.toDouble() ?? 0.0,
      st: measurements['st']?.toDouble() ?? 0.0,
      rr: measurements['rr']?.toDouble() ?? 0.0,
      qt: measurements['qt']?.toDouble() ?? 0.0,
      qtc: measurements['qtc']?.toDouble() ?? 0.0,
      qrs: measurements['qrs']?.toDouble() ?? 0.0,
      pAxis: measurements['pAxis']?.toDouble() ?? 0.0,
      qrsAxis: measurements['qrsAxis']?.toDouble() ?? 0.0,
      tAxis: measurements['tAxis']?.toDouble() ?? 0.0,
    );
  }

  EcgMeasurements copyWith({
    double? hr,
    double? pr,
    double? st,
    double? rr,
    double? qt,
    double? qtc,
    double? qrs,
    double? pAxis,
    double? qrsAxis,
    double? tAxis,
  }) {
    return EcgMeasurements(
      hr: hr ?? this.hr,
      pr: pr ?? this.pr,
      st: st ?? this.st,
      rr: rr ?? this.rr,
      qt: qt ?? this.qt,
      qtc: qtc ?? this.qtc,
      qrs: qrs ?? this.qrs,
      pAxis: pAxis ?? this.pAxis,
      qrsAxis: qrsAxis ?? this.qrsAxis,
      tAxis: tAxis ?? this.tAxis,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hr': hr,
      'pr': pr,
      'st': st,
      'rr': rr,
      'qt': qt,
      'qtc': qtc,
      'qrs': qrs,
      'pAxis': pAxis,
      'qrsAxis': qrsAxis,
      'tAxis': tAxis,
    };
  }
}
