import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/core/network/api_error_parser.dart';
import 'package:elite_academy/features/learning/data/datasources/learning_remote_data_source.dart';
import 'package:elite_academy/features/learning/data/models/enrollment_model.dart';
import 'package:elite_academy/features/learning/data/models/lesson_model.dart';

class LearningRemoteDataSourceImpl implements LearningRemoteDataSource {
  LearningRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<EnrollmentModel>> getEnrollments() async {
    final response = await _client.get(ApiConstants.studentEnrollments);
    final list = _enrollmentsList(response);
    return list
        .whereType<Map>()
        .map((e) => EnrollmentModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<EnrollmentModel> getEnrollmentDetail(String id) async {
    final response =
        await _client.get(ApiConstants.studentEnrollmentById(id));
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      throw Exception('Invalid enrollment detail response');
    }
    return EnrollmentModel.fromJson(_unwrapEnrollment(data));
  }

  static List<dynamic> _enrollmentsList(Response<dynamic> response) {
    final list = ApiClient.dataAsList(response);
    if (list.isNotEmpty) return list;
    final items = ApiClient.dataAsItems(response);
    if (items.isNotEmpty) return items;
    final data = ApiClient.dataAsMap(response);
    if (data == null) return const [];
    for (final key in ['enrollments', 'results', 'docs']) {
      final value = data[key];
      if (value is List && value.isNotEmpty) return value;
    }
    return const [];
  }

  static Map<String, dynamic> _unwrapEnrollment(Map<String, dynamic> data) {
    for (final key in ['enrollment', 'item', 'record']) {
      final nested = data[key];
      if (nested is Map) return Map<String, dynamic>.from(nested);
    }
    return data;
  }

  @override
  Future<LessonModel> getLesson(String id) async {
    final path = ApiConstants.studentLessonById(id);
    final fullUrl = '${ApiConstants.baseUrl}$path';
    debugPrint('[ProgressDebug] ========== GET LESSON ==========');
    debugPrint('[ProgressDebug] lessonId=$id');
    debugPrint('[ProgressDebug] GET endpoint=$fullUrl');

    final response = await _client.get(path);
    final raw = response.data;
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      debugPrint('[ProgressDebug] GET status=${response.statusCode}');
      debugPrint('[ProgressDebug] GET raw body=${_safeJson(raw)}');
      throw Exception('Invalid lesson response');
    }

    _logProgressFieldsFromMap('GET lesson response.data', data);
    if (raw is Map) {
      _logProgressFieldsFromMap(
        'GET lesson raw root',
        Map<String, dynamic>.from(raw),
      );
    }

    final lesson = LessonModel.fromJson(data);
    debugPrint('[VideoDebug] rawUrl=${lesson.videoUrl}');
    debugPrint('[VideoDebug] videoId=${lesson.bunnyVideoId}');
    debugPrint('[VideoDebug] libraryId=${lesson.bunnyLibraryId}');
    debugPrint('[VideoDebug] embedUrl=${lesson.embedUrl}');
    debugPrint(
      '[ProgressDebug] parsed lastPositionSeconds=${lesson.lastPositionSeconds}',
    );
    debugPrint('[ProgressDebug] parsed isCompleted=${lesson.isCompleted}');
    debugPrint('[ProgressDebug] ========== END GET LESSON ==========');
    return lesson;
  }

  @override
  Future<void> reportLessonProgress({
    required String lessonId,
    required bool isCompleted,
    int? lastPositionSeconds,
  }) async {
    final position =
        (lastPositionSeconds ?? 0) < 0 ? 0 : (lastPositionSeconds ?? 0);
    final path = ApiConstants.studentLessonProgress(lessonId);
    final fullUrl = '${ApiConstants.baseUrl}$path';
    final body = <String, dynamic>{
      'isCompleted': isCompleted,
      'lastPositionSeconds': position,
    };

    // Snapshot progress BEFORE save (same GET the app uses on open).
    Map<String, dynamic>? beforeMap;
    try {
      final beforeRes =
          await _client.dio.get(ApiConstants.studentLessonById(lessonId));
      beforeMap = ApiClient.dataAsMap(beforeRes);
      debugPrint('[ProgressDebug] ----- GET BEFORE SAVE -----');
      debugPrint('[ProgressDebug] status=${beforeRes.statusCode}');
      if (beforeMap != null) {
        _logProgressFieldsFromMap('before-save', beforeMap);
      } else {
        debugPrint('[ProgressDebug] before-save body=${_safeJson(beforeRes.data)}');
      }
    } catch (error) {
      debugPrint('[ProgressDebug] GET before-save FAILED: $error');
    }

    debugPrint('[Progress] ========== POST PROGRESS ==========');
    debugPrint('[Progress] lessonId=$lessonId');
    debugPrint('[Progress] POST body=${jsonEncode(body)}');
    debugPrint(
      '[ProgressDebug] request headers (redacted)='
      '${_redactedHeaders(_client.dio.options.headers)}',
    );

    try {
      final response = await _client.dio.post<dynamic>(
        path,
        data: body,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      debugPrint('[Progress] POST status=${response.statusCode}');
      debugPrint(
        '[Progress] returned body=${_safeJson(response.data)}',
      );
      debugPrint(
        '[ProgressDebug] actual request headers (redacted)='
        '${_redactedHeaders(Map<String, dynamic>.from(response.requestOptions.headers))}',
      );
      debugPrint('[ProgressDebug] ========== END POST PROGRESS ==========');

      // Prove whether backend actually persisted.
      try {
        final afterRes =
            await _client.dio.get(ApiConstants.studentLessonById(lessonId));
        final afterMap = ApiClient.dataAsMap(afterRes);
        debugPrint('[ProgressDebug] ----- GET AFTER SAVE -----');
        debugPrint('[ProgressDebug] status=${afterRes.statusCode}');
        if (afterMap != null) {
          _logProgressFieldsFromMap('after-save', afterMap);
          final beforePos =
              beforeMap == null ? null : _extractLastPosition(beforeMap);
          final afterPos = _extractLastPosition(afterMap);
          debugPrint(
            '[ProgressDebug] VERDICT lastPositionSeconds '
            'before=$beforePos after=$afterPos '
            'posted=$position '
            'changed=${beforePos != afterPos} '
            'matchesPosted=${afterPos == position}',
          );
        } else {
          debugPrint(
            '[ProgressDebug] after-save body=${_safeJson(afterRes.data)}',
          );
        }
      } catch (error) {
        debugPrint('[ProgressDebug] GET after-save FAILED: $error');
      }
    } on DioException catch (error) {
      debugPrint('[ProgressDebug] ========== POST FAILED ==========');
      debugPrint('[ProgressDebug] DioException.type=${error.type}');
      debugPrint('[ProgressDebug] status=${error.response?.statusCode}');
      debugPrint(
        '[ProgressDebug] response body=${_safeJson(error.response?.data)}',
      );
      debugPrint('[ProgressDebug] message=${error.message}');
      debugPrint('[ProgressDebug] error=$error');
      throw ApiException(ApiErrorParser.fromDio(error));
    } catch (error, stack) {
      debugPrint('[ProgressDebug] POST unexpected error=$error');
      debugPrint('[ProgressDebug] stack=$stack');
      throw ApiException(UnknownFailure(message: error.toString()));
    }
  }

  static void _logProgressFieldsFromMap(String label, Map<String, dynamic> map) {
    debugPrint('[ProgressDebug] $label keys=${map.keys.toList()}');
    for (final key in [
      'lastPositionSeconds',
      'progressSeconds',
      'lastPosition',
      'positionSeconds',
      'watchedSeconds',
      'isCompleted',
      'completed',
      'progress',
      'watchProgress',
      'studentProgress',
    ]) {
      if (map.containsKey(key)) {
        debugPrint('[ProgressDebug] $label.$key=${map[key]}');
      }
    }
  }

  static int? _extractLastPosition(Map<String, dynamic> map) {
    final direct = map['lastPositionSeconds'] ??
        map['progressSeconds'] ??
        map['lastPosition'] ??
        map['positionSeconds'];
    if (direct is num) return direct.round();
    final progress = map['progress'];
    if (progress is Map) {
      final nested = progress['lastPositionSeconds'] ??
          progress['positionSeconds'] ??
          progress['seconds'];
      if (nested is num) return nested.round();
    }
    return int.tryParse(direct?.toString() ?? '');
  }

  static Map<String, dynamic> _redactedHeaders(Map<String, dynamic> headers) {
    final copy = Map<String, dynamic>.from(headers);
    for (final key in copy.keys.toList()) {
      final lower = key.toLowerCase();
      if (lower == 'authorization' || lower.contains('token')) {
        final value = copy[key]?.toString() ?? '';
        copy[key] = value.isEmpty
            ? '<empty>'
            : '<redacted len=${value.length}>';
      }
    }
    return copy;
  }

  static String _safeJson(dynamic value) {
    try {
      return jsonEncode(value);
    } catch (_) {
      return value.toString();
    }
  }

  @override
  Future<List<LessonQuestionModel>> getLessonQuestions(String lessonId) async {
    final response =
        await _client.get(ApiConstants.studentLessonQuestions(lessonId));
    final list = ApiClient.dataAsList(response);
    return list
        .whereType<Map>()
        .map((e) => LessonQuestionModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<LessonQuestionModel> createLessonQuestion({
    required String lessonId,
    required String questionText,
  }) async {
    final response = await _client.post(
      ApiConstants.studentLessonQuestions(lessonId),
      data: {
        'questionText': questionText,
      },
    );
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      throw Exception('Invalid create question response');
    }
    return LessonQuestionModel.fromJson(data);
  }

  @override
  Future<List<LessonNoteModel>> getLessonNotes(String lessonId) async {
    final response =
        await _client.get(ApiConstants.studentLessonNotes(lessonId));
    final list = ApiClient.dataAsList(response);
    return list
        .whereType<Map>()
        .map((e) => LessonNoteModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<LessonNoteModel> createLessonNote({
    required String lessonId,
    required String content,
  }) async {
    final response = await _client.post(
      ApiConstants.studentLessonNotes(lessonId),
      data: {
        'content': content,
      },
    );
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      throw Exception('Invalid create note response');
    }
    return LessonNoteModel.fromJson(data);
  }
}
