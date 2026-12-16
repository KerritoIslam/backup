extension DurationExtension on Duration {
  String get formatDuration {
    Duration duration = this;
    int? hours = duration.inHours;
    int minutes = (duration.inMinutes % 60);
    int seconds = (duration.inSeconds % 60);

    String formattedDuration = '${_twoDigits(minutes)}:${_twoDigits(seconds)}';
    if (hours != 0) {
      formattedDuration = "${_twoDigits(hours)}:$formattedDuration";
    }
    return formattedDuration;
  }

  String _twoDigits(int n) => (n >= 10) ? '$n' : '0$n';
}
