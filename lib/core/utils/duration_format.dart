/// « 04:09 », ou « 1:04:09 » au-delà d'une heure.
String formatDuration(Duration duration) {
  String two(int value) => value.toString().padLeft(2, '0');
  final minutes = two(duration.inMinutes.remainder(60));
  final seconds = two(duration.inSeconds.remainder(60));
  return duration.inHours > 0
      ? '${duration.inHours}:$minutes:$seconds'
      : '$minutes:$seconds';
}

/// Compte à rebours : arrondi au-dessus, pour n'afficher 0 qu'à la fin.
int secondsLeft(Duration duration) => (duration.inMilliseconds / 1000).ceil();
