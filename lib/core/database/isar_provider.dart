import 'package:drive_tunes/core/database/database.dart';
import 'package:isar_community/isar.dart';

/// A [Database] backed by Isar that exposes its opened [Isar] instance.
abstract interface class IsarProvider implements Database {
  Isar get instance;
}
