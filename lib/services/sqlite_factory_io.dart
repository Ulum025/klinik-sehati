import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

DatabaseFactory? _cachedFactory;

DatabaseFactory resolveSqliteFactory() {
  if (_cachedFactory != null) return _cachedFactory!;
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    _cachedFactory = databaseFactoryFfi;
  } else {
    _cachedFactory = databaseFactory;
  }
  return _cachedFactory!;
}
