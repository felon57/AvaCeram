import 'package:sqflite_common/sqlite_api.dart';

DatabaseFactory get databaseFactory => throw UnsupportedError(
  'Ava Ceram database is not configured for this platform.',
);

Future<String> databaseDirectory() => Future.error(
  UnsupportedError('Ava Ceram database is not configured for this platform.'),
);
