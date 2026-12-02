import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:drive_tunes/core/app_exceptions.dart';
import 'package:drive_tunes/core/database/isar_database_impl.dart';
import 'package:drive_tunes/core/logger/app_logger.dart';
import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/data/datasources/isar_database_data_source.dart';
import 'package:drive_tunes/features/library/domain/value_objects/synchronization_result_value_object.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// Resolves the host-platform Isar Core native library shipped inside the
/// `isar_community_flutter_libs` package (via `.dart_tool/package_config.json`)
/// and initializes Isar Core with it.
///
/// `flutter test` does not bundle plugin native binaries the way a built
/// app does, so `Isar.open()` cannot find `libisar.*` on its own when run
/// directly from this package's project root. Pointing Isar Core at the
/// prebuilt binary that already ships inside the pub-cached plugin package
/// keeps this test fully offline and hermetic (no network download).
Future<void> _initializeIsarCoreForHostTests() async {
  final configFile = File('.dart_tool/package_config.json');
  final config =
      jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final packages = config['packages'] as List<dynamic>;
  final entry = packages.firstWhere(
    (dynamic package) =>
        (package as Map<String, dynamic>)['name'] ==
        'isar_community_flutter_libs',
  ) as Map<String, dynamic>;
  var rootUri = entry['rootUri'] as String;
  if (!rootUri.endsWith('/')) rootUri = '$rootUri/';
  final pkgRoot = Uri.parse(rootUri);

  String resolve(String relativePath) =>
      File.fromUri(pkgRoot.resolve(relativePath)).path;

  await Isar.initializeIsarCore(
    libraries: {
      Abi.macosArm64: resolve('macos/libisar.dylib'),
      Abi.macosX64: resolve('macos/libisar.dylib'),
      Abi.linuxX64: resolve('linux/libisar.so'),
      Abi.windowsX64: resolve('windows/libisar.dll'),
    },
  );
}

final class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.documentsPath);

  final String documentsPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => documentsPath;
}

final class _FakeAppLogger implements AppLogger {
  final List<String> errorMessages = [];

  @override
  void debug(String message) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    errorMessages.add(message);
  }

  @override
  void info(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) {}
}

Song _song(int id, {String title = 'Song'}) => Song(
  id: id,
  title: title,
  duration: const Duration(seconds: 150),
  source: Uri.parse('file:///song-$id.mp3'),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('IsarDatabaseDatasource', () {
    late Directory tempDir;
    late IsarDatabase database;
    late _FakeAppLogger logger;
    late IsarDatabaseDatasource dataSource;

    setUpAll(_initializeIsarCoreForHostTests);

    setUp(() async {
      tempDir = Directory.systemTemp.createTempSync('isar_database_test_');
      PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
      database = IsarDatabase();
      await database.initialize();
      logger = _FakeAppLogger();
      dataSource = IsarDatabaseDatasource(isar: database, logger: logger);
    });

    tearDown(() async {
      // Some error-path tests below close the database themselves to force
      // a failure; closing an already-closed Isar instance throws, so this
      // is tolerated here instead of double-failing the test.
      try {
        await database.close();
      } catch (_) {
        // already closed by the test body.
      }
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('saveSongs should persist songs retrievable by getSongs', () async {
      await dataSource.saveSongs([_song(1), _song(2)]);

      final songs = await dataSource.getSongs();

      expect(songs.map((s) => s.id).toSet(), equals({1, 2}));
    });

    test('getSongs should return an empty list when the database is empty', () async {
      final songs = await dataSource.getSongs();

      expect(songs, isEmpty);
    });

    test('getSong should return null when the id does not exist', () async {
      final song = await dataSource.getSong('999');

      expect(song, isNull);
    });

    test('getSong should return the matching song when it exists', () async {
      // getSong resolves by the domain songId, not Isar's internal Id.
      await dataSource.saveSongs([_song(7)]);

      final song = await dataSource.getSong('7');

      expect(song, isNotNull);
      expect(song!.id, equals(7));
    });

    test(
      'searchSong should return songs whose title contains the query (case-sensitive, per current implementation)',
      () async {
        // NOTE: titleContains() is called without `caseSensitive: false` in
        // IsarDatabaseDatasource.searchSong, so matching is case-sensitive
        // as currently implemented.
        await dataSource.saveSongs([
          _song(1, title: 'Hit The Road Jack'),
          _song(2, title: 'Georgia On My Mind'),
        ]);

        final results = await dataSource.searchSong('Road');

        expect(results, hasLength(1));
        expect(results.first.title, equals('Hit The Road Jack'));
      },
    );

    test('deleteSongs should remove rows by domain songId', () async {
      // Saving 100 first shifts Isar's internal auto-increment Ids away from
      // the domain songIds, so a delete by internal Id would hit the wrong row.
      await dataSource.saveSongs([_song(100), _song(5), _song(6)]);
      await dataSource.deleteSongs(['5']);
      final remaining = await dataSource.getSongs();
      expect(remaining.map((s) => s.id).toSet(), equals({100, 6}));
    });

    test(
      'synchronize should upsert newSongs and remove deletedSongIds by songId',
      () async {
        await dataSource.saveSongs([_song(1), _song(2)]);

        await dataSource.synchronize(
          SynchronizationResultValueObject(
            newSongs: [_song(3)],
            updatedSongs: const [],
            deletedSongIds: [2],
          ),
        );

        final songs = await dataSource.getSongs();
        expect(songs.map((s) => s.id).toSet(), equals({1, 3}));
      },
    );

    group('error paths', () {
      test(
        'deleteSongs should log and throw UnknownException when an id cannot be parsed',
        () async {
          await expectLater(
            dataSource.deleteSongs(['not-a-number']),
            throwsA(isA<UnknownException>()),
          );
          expect(logger.errorMessages, isNotEmpty);
        },
      );

      test(
        'getSong should log and throw UnknownException when the id cannot be parsed',
        () async {
          await expectLater(
            dataSource.getSong('not-a-number'),
            throwsA(isA<UnknownException>()),
          );
          expect(logger.errorMessages, isNotEmpty);
        },
      );

      test(
        'saveSongs should log and throw UnknownException when the underlying write fails',
        () async {
          await database.close();

          await expectLater(
            dataSource.saveSongs([_song(1)]),
            throwsA(isA<UnknownException>()),
          );
          expect(logger.errorMessages, isNotEmpty);
        },
      );

      test(
        'getSongs should log and throw UnknownException when the underlying read fails',
        () async {
          await database.close();

          await expectLater(
            dataSource.getSongs(),
            throwsA(isA<UnknownException>()),
          );
          expect(logger.errorMessages, isNotEmpty);
        },
      );

      test(
        'searchSong should log and throw UnknownException when the underlying read fails',
        () async {
          await database.close();

          await expectLater(
            dataSource.searchSong('anything'),
            throwsA(isA<UnknownException>()),
          );
          expect(logger.errorMessages, isNotEmpty);
        },
      );

      test(
        'synchronize should log and throw UnknownException when the underlying write fails',
        () async {
          await database.close();

          await expectLater(
            dataSource.synchronize(
              SynchronizationResultValueObject(
                newSongs: const [],
                updatedSongs: const [],
                deletedSongIds: const [],
              ),
            ),
            throwsA(isA<UnknownException>()),
          );
          expect(logger.errorMessages, isNotEmpty);
        },
      );
    });
  });
}
