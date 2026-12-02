import 'package:drive_tunes/core/app_exceptions.dart';
import 'package:drive_tunes/core/logger/app_logger.dart';
import 'package:drive_tunes/features/library/data/datasources/device_datasource.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:on_audio_query/on_audio_query.dart';

class _MockOnAudioQuery extends Mock implements OnAudioQuery {}

final class _FakeAppLogger implements AppLogger {
  @override
  void debug(String message) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void info(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) {}
}

SongModel _songModel(Map<String, dynamic> info) => SongModel(info);

void main() {
  group('DeviceDatasource', () {
    late _MockOnAudioQuery audioQuery;
    late DeviceDatasource dataSource;

    setUp(() {
      audioQuery = _MockOnAudioQuery();
      dataSource = DeviceDatasource(audioQuery: audioQuery, logger: _FakeAppLogger());
    });

    void mockQuerySongs(List<SongModel> songs) {
      when(
        () => audioQuery.querySongs(
          ignoreCase: true,
          orderType: OrderType.ASC_OR_SMALLER,
          uriType: UriType.EXTERNAL,
        ),
      ).thenAnswer((_) async => songs);
    }

    test('should map queried songs to the expected key/value shape', () async {
      mockQuerySongs([
        _songModel({
          '_id': 10,
          'title': 'Mapped Song',
          '_data': '/storage/song.mp3',
          'duration': 200000,
          'artist_id': 5,
          'album_id': 7,
        }),
      ]);

      final result = await dataSource.scanMediaLibrary();

      expect(result, hasLength(1));
      expect(result.first['id'], equals('10'));
      expect(result.first['title'], equals('Mapped Song'));
      expect(result.first['source'], equals('/storage/song.mp3'));
      expect(result.first['duration'], equals(200000));
      expect(result.first['artistIds'], equals(['5']));
      expect(result.first['albumId'], equals('7'));
    });

    test(
      'should default duration to 0 when SongModel.duration is null',
      () async {
        mockQuerySongs([
          _songModel({
            '_id': 1,
            'title': 'No Duration',
            '_data': '/storage/song.mp3',
            'artist_id': 1,
          }),
        ]);

        final result = await dataSource.scanMediaLibrary();

        expect(result.first['duration'], equals(0));
      },
    );

    test(
      'should default albumId to null when SongModel.albumId is null',
      () async {
        mockQuerySongs([
          _songModel({
            '_id': 1,
            'title': 'No Album',
            '_data': '/storage/song.mp3',
            'duration': 1000,
            'artist_id': 1,
          }),
        ]);

        final result = await dataSource.scanMediaLibrary();

        expect(result.first['albumId'], isNull);
      },
    );

    test(
      'should throw PermissionException when the platform exception code is MissingPermissions',
      () async {
        when(
          () => audioQuery.querySongs(
            ignoreCase: true,
            orderType: OrderType.ASC_OR_SMALLER,
            uriType: UriType.EXTERNAL,
          ),
        ).thenThrow(
          PlatformException(code: 'MissingPermissions', message: 'denied'),
        );

        expect(
          () => dataSource.scanMediaLibrary(),
          throwsA(isA<PermissionException>()),
        );
      },
    );

    test(
      'should throw UnknownException when the platform exception has another code',
      () async {
        when(
          () => audioQuery.querySongs(
            ignoreCase: true,
            orderType: OrderType.ASC_OR_SMALLER,
            uriType: UriType.EXTERNAL,
          ),
        ).thenThrow(PlatformException(code: 'OTHER_ERROR'));

        expect(
          () => dataSource.scanMediaLibrary(),
          throwsA(isA<UnknownException>()),
        );
      },
    );

    test(
      'should throw UnknownException when an unrelated exception is thrown',
      () async {
        when(
          () => audioQuery.querySongs(
            ignoreCase: true,
            orderType: OrderType.ASC_OR_SMALLER,
            uriType: UriType.EXTERNAL,
          ),
        ).thenThrow(Exception('unexpected'));

        expect(
          () => dataSource.scanMediaLibrary(),
          throwsA(isA<UnknownException>()),
        );
      },
    );
  });
}
