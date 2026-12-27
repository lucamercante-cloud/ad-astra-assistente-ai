String _two(int value) => value.toString().padLeft(2, '0');

String formatDuration(Duration value) {
  final minutes = _two(value.inMinutes.remainder(60));
  final seconds = _two(value.inSeconds.remainder(60));
  return value.inHours > 0
      ? '${value.inHours}:$minutes:$seconds'
      : '$minutes:$seconds';
}

String formatDateTime(DateTime value) =>
    '${_two(value.day)}/${_two(value.month)}/${value.year} '
    'alle ${_two(value.hour)}:${_two(value.minute)}';

const _weekdays = ['lun', 'mar', 'mer', 'gio', 'ven', 'sab', 'dom'];
const _months = [
  'gennaio',
  'febbraio',
  'marzo',
  'aprile',
  'maggio',
  'giugno',
  'luglio',
  'agosto',
  'settembre',
  'ottobre',
  'novembre',
  'dicembre',
];

String formatDay(DateTime value) =>
    '${_weekdays[value.weekday - 1]} ${value.day} ${_months[value.month - 1]}';
