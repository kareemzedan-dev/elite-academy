import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';

class LessonPlayerDemoData {
  LessonPlayerDemoData._();

  static const LessonPlayerData demo = LessonPlayerData(
    lessonNumber: 6,
    durationLabelKey: 'lesson_player_duration_value',
    progress: 0.64,
    positionLabel: '00:06:34',
    durationTotalLabel: '00:09:28',
    thumbnailAsset: AssetsManager.videoThum,
    aboutKey: 'lesson_player_about_body',
    attachments: [
      LessonAttachment(
        nameKey: 'lesson_player_attachment_1',
        sizeKey: 'lesson_player_attachment_size_1',
      ),
      LessonAttachment(
        nameKey: 'lesson_player_attachment_2',
        sizeKey: 'lesson_player_attachment_size_1',
      ),
      LessonAttachment(
        nameKey: 'lesson_player_attachment_3',
        sizeKey: 'lesson_player_attachment_size_1',
      ),
    ],
    notes: [
      LessonNote(
        id: 'n1',
        bodyKey: 'lesson_player_note_1',
        timeKey: 'lesson_player_note_time_1',
      ),
      LessonNote(
        id: 'n2',
        bodyKey: 'lesson_player_note_1',
        timeKey: 'lesson_player_note_time_2',
      ),
    ],
    questions: [
      LessonQuestion(
        id: 'q1',
        userNameKey: 'course_details_reviewer_1',
        timeKey: 'lesson_player_note_time_1',
        questionKey: 'lesson_player_question_1',
        answerKey: 'lesson_player_answer_1',
        avatarAsset: AssetsManager.userAvatar,
      ),
      LessonQuestion(
        id: 'q2',
        userNameKey: 'course_details_reviewer_2',
        timeKey: 'lesson_player_note_time_2',
        questionKey: 'lesson_player_question_1',
        answerKey: 'lesson_player_answer_1',
        avatarAsset: AssetsManager.avatar,
      ),
    ],
  );
}
