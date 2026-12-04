import 'dart:math';

final _random = Random();

const _adjectives = [
  'brave', 'calm', 'eager', 'fancy', 'gentle', 'happy', 'jolly', 'kind', //
  'lively', 'merry', 'nice', 'proud', 'silly', 'witty', 'zany', 'bright',
];
const _nouns = [
  'otter', 'falcon', 'panda', 'tiger', 'koala', 'lynx', 'heron', 'badger', //
  'raven', 'gecko', 'bison', 'moose', 'whale', 'crane', 'llama', 'yak',
];

String _pick(List<String> words) => words[_random.nextInt(words.length)];

/// A readable random user id, such as `happy-otter-42`.
String randomUserId() =>
    '${_pick(_adjectives)}-${_pick(_nouns)}-${_random.nextInt(100)}';

/// A random call id, short enough to read out.
String randomCallId() {
  const alphabet = 'abcdefghijkmnpqrstuvwxyz23456789';
  return List.generate(10, (_) => alphabet[_random.nextInt(alphabet.length)])
      .join();
}
