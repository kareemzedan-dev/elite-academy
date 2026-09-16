import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/navigation/app_navigator.dart';
import 'package:elite_academy/features/assignment/presentation/views/assignment_view.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificate_view.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificates_view.dart';
import 'package:elite_academy/features/chat/presentation/chat_navigator.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/lesson_player/presentation/views/lesson_player_view.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';
import 'package:elite_academy/features/notifications/presentation/views/notifications_view.dart';
import 'package:elite_academy/features/orders/domain/usecases/get_order_by_id_usecase.dart';
import 'package:elite_academy/features/orders/presentation/views/order_details_view.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_intro_view.dart';

enum NotificationNavKind {
  chat,
  certificate,
  quiz,
  assignment,
  lesson,
  course,
  order,
  list,
}

class NotificationRouter {
  NotificationRouter._();

  static NotificationItem? _pendingLaunch;
  static bool _shellReady = false;

  static Future<void> handleLaunch(NotificationItem item) async {
    if (_shellReady) {
      await openFromAnywhere(item);
      return;
    }
    _pendingLaunch = item;
  }

  static Future<void> onShellReady() async {
    _shellReady = true;
    final pending = _pendingLaunch;
    _pendingLaunch = null;
    if (pending != null) {
      await openFromAnywhere(pending);
    }
  }

  static void onShellDisposed() {
    _shellReady = false;
  }

  @visibleForTesting
  static NotificationNavKind classify({
    String? type,
    String? relatedEntityType,
  }) {
    final entityType = (relatedEntityType ?? '').trim().toLowerCase();
    final normalizedType = (type ?? '').trim().toLowerCase();

    if (_isChat(normalizedType, entityType)) {
      return NotificationNavKind.chat;
    }
    if (_isCertificate(normalizedType, entityType)) {
      return NotificationNavKind.certificate;
    }
    if (_isQuiz(normalizedType, entityType)) {
      return NotificationNavKind.quiz;
    }
    if (_isAssignment(normalizedType, entityType)) {
      return NotificationNavKind.assignment;
    }
    if (_isLesson(normalizedType, entityType)) {
      return NotificationNavKind.lesson;
    }
    if (_isCourse(normalizedType, entityType)) {
      return NotificationNavKind.course;
    }
    if (_isOrder(normalizedType, entityType)) {
      return NotificationNavKind.order;
    }
    return NotificationNavKind.list;
  }

  static Future<void> open(
    BuildContext context,
    NotificationItem item,
  ) async {
    final target = _describe(item);
    debugPrint('[NotificationDebug] navigation target=$target');

    final entityId = (item.relatedEntityId ?? '').trim();
    final kind = classify(
      type: item.type,
      relatedEntityType: item.relatedEntityType,
    );

    switch (kind) {
      case NotificationNavKind.chat:
        await ChatNavigator.openInbox(context);
        return;
      case NotificationNavKind.certificate:
        if (!context.mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => entityId.isEmpty
                ? const CertificatesView()
                : CertificateView(certificateId: entityId),
          ),
        );
        return;
      case NotificationNavKind.quiz:
        if (!context.mounted || entityId.isEmpty) break;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => QuizIntroView(quizId: entityId),
          ),
        );
        return;
      case NotificationNavKind.assignment:
        if (!context.mounted || entityId.isEmpty) break;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AssignmentView(assignmentId: entityId),
          ),
        );
        return;
      case NotificationNavKind.lesson:
        if (!context.mounted || entityId.isEmpty) break;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LessonPlayerView(lessonId: entityId),
          ),
        );
        return;
      case NotificationNavKind.course:
        if (entityId.isEmpty) break;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CourseHomeView(courseId: entityId),
          ),
        );
        return;
      case NotificationNavKind.order:
        if (entityId.isEmpty) break;
        final opened = await _openOrder(context, entityId);
        if (opened) return;
      case NotificationNavKind.list:
        break;
    }

    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationsView(),
      ),
    );
  }

  static Future<void> openFromAnywhere(NotificationItem item) async {
    final context = AppNavigator.key.currentContext;
    if (context == null) {
      debugPrint(
        '[NotificationDebug] navigation target=notifications (no ctx)',
      );
      return;
    }
    await open(context, item);
  }

  static Future<bool> _openOrder(BuildContext context, String orderId) async {
    try {
      final useCase = context.read<GetOrderByIdUseCase>();
      final result = await useCase(orderId);
      final order = result.dataOrNull;
      if (order == null || !context.mounted) return false;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailsView(order: order),
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static bool _isChat(String type, String entityType) {
    return type == 'chat_message' ||
        type == 'chat_report_update' ||
        type == 'admin_support_message' ||
        type == 'admin_chat_report' ||
        entityType == 'conversation' ||
        entityType == 'chat';
  }

  static bool _isCertificate(String type, String entityType) {
    return entityType == 'certificate' ||
        type.contains('certificate') ||
        type.contains('certificat');
  }

  static bool _isQuiz(String type, String entityType) {
    return entityType == 'quiz' ||
        type == 'quiz' ||
        type.contains('quiz');
  }

  static bool _isAssignment(String type, String entityType) {
    return entityType == 'assignment' ||
        type == 'assignment' ||
        type.contains('assignment') ||
        type.contains('homework');
  }

  static bool _isLesson(String type, String entityType) {
    return entityType == 'lesson' ||
        type == 'lesson' ||
        type.endsWith('_lesson');
  }

  static bool _isCourse(String type, String entityType) {
    if (_isLesson(type, entityType) ||
        _isQuiz(type, entityType) ||
        _isAssignment(type, entityType)) {
      return false;
    }
    return entityType == 'course';
  }

  static bool _isOrder(String type, String entityType) {
    return type == 'order_status' ||
        type == 'quote_ready' ||
        type == 'payment_approved_course' ||
        type == 'payment_reminder' ||
        type == 'admin_order_pending' ||
        type == 'admin_receipt_uploaded' ||
        entityType == 'order' ||
        entityType == 'service';
  }

  static String _describe(NotificationItem item) {
    return '${item.type ?? 'unknown'}:${item.relatedEntityType ?? ''}:${item.relatedEntityId ?? ''}';
  }
}
