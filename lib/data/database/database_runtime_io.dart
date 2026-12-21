import 'dart:io';

import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

// LOCAL REVIEW PATCH: desktop needs the FFI factory.
DatabaseFactory get databaseFactory {
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    ffi.sqfliteFfiInit();
    return ffi.databaseFactoryFfi;
  }
  return sqflite.databaseFactory;
}

Future<String> databaseDirectory() => databaseFactory.getDatabasesPath();
