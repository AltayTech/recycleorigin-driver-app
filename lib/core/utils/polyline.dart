import 'package:latlong2/latlong.dart';

/// Decodes a Google-style encoded polyline (OSRM `polyline6` uses
/// [precision] 6). Returns an empty list for null/empty or malformed input.
List<LatLng> decodePolyline(String? encoded, {int precision = 6}) {
  if (encoded == null || encoded.isEmpty) {
    return const <LatLng>[];
  }
  final factor = _pow10(precision);
  final points = <LatLng>[];
  var index = 0;
  var lat = 0;
  var lng = 0;
  try {
    while (index < encoded.length) {
      final dLat = _next(encoded, index);
      index = dLat.$2;
      final dLng = _next(encoded, index);
      index = dLng.$2;
      lat += dLat.$1;
      lng += dLng.$1;
      points.add(LatLng(lat / factor, lng / factor));
    }
  } on RangeError {
    return const <LatLng>[];
  } on FormatException {
    return const <LatLng>[];
  }
  return points;
}

(int, int) _next(String s, int start) {
  var result = 0;
  var shift = 0;
  var i = start;
  int b;
  do {
    if (i >= s.length) {
      throw const FormatException('truncated polyline');
    }
    b = s.codeUnitAt(i++) - 63;
    result |= (b & 0x1f) << shift;
    shift += 5;
  } while (b >= 0x20);
  final value = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
  return (value, i);
}

double _pow10(int n) {
  var v = 1.0;
  for (var i = 0; i < n; i++) {
    v *= 10;
  }
  return v;
}
