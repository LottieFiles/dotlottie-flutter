/// Extracts the initial `marker` value to forward to dotlottie-web's `Config`.
///
/// Returns `null` when [config] does not contain a non-empty `marker` string.
String? extractWebInitialMarker(Map<String, dynamic> config) {
  final marker = config['marker'];
  if (marker is String && marker.isNotEmpty) {
    return marker;
  }
  return null;
}
