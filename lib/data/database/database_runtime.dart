import 'database_runtime_stub.dart'
    if (dart.library.io) 'database_runtime_io.dart'
    if (dart.library.html) 'database_runtime_web.dart'
    as runtime;

import 'package:sqflite_common/sqlite_api.dart';

DatabaseFactory get applicationDatabaseFactory => runtime.databaseFactory;

Future<String> applicationDatabaseDirectory() => runtime.databaseDirectory();
