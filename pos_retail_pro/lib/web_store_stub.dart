import 'web_store.dart';

/// Used on Android / iOS / desktop, where SQLite is used instead.
Future<WebStore> openWebStore() async =>
    throw UnsupportedError('Web storage is only available on web.');
