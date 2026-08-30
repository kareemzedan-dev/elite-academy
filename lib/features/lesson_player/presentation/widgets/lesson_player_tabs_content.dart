import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/utils/remote_file_actions.dart';
import 'package:elite_academy/core/widgets/user_avatar.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_draft_composer.dart';

class LessonAboutTab extends StatelessWidget {
  const LessonAboutTab({super.key, required this.aboutKey});

  final String aboutKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      width: double.infinity,
      child: Text(
        context.displayText(aboutKey),
        textAlign: TextAlign.start,
        style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
          fontSize: AppSizes.sp13,
          height: 1.55,
        ),
      ),
    );
  }
}

class LessonAttachmentsTab extends StatelessWidget {
  const LessonAttachmentsTab({super.key, required this.attachments});

  final List<LessonAttachment> attachments;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('lesson_player_attachments_title'),
            textAlign: TextAlign.start,
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp15,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.h12),
          for (var i = 0; i < attachments.length; i++) ...[
            if (i > 0) SizedBox(height: AppSizes.h10),
            _AttachmentCard(item: attachments[i]),
          ],
        ],
      ),
    );
  }
}

class _AttachmentCard extends StatelessWidget {
  const _AttachmentCard({required this.item});

  final LessonAttachment item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.8)),
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.w(36),
            height: AppSizes.w(36),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark
                  ? ColorsManager.primary.withValues(alpha: 0.15)
                  : const Color(0xFFE8F1FF),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              AssetsManager.documentIcon,
              width: AppSizes.sp16,
              height: AppSizes.sp16,
              matchTextDirection: false,
              colorFilter: const ColorFilter.mode(
                Color(0xFF5B8DEF),
                BlendMode.srcIn,
              ),
            ),
          ),
          SizedBox(width: AppSizes.p10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.displayText(item.nameKey),
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSizes.h4),
                Text(
                  context.displayText(item.sizeKey),
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(fontSize: AppSizes.sp11),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => RemoteFileActions.preview(
              context,
              rawUrl: item.url,
              fileName: item.nameKey,
            ),
            customBorder: const CircleBorder(),
            child: Container(
              width: AppSizes.w(32),
              height: AppSizes.w(32),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: ColorsManager.otpActiveFill,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                AssetsManager.eyeIcon,
                width: AppSizes.sp14,
                height: AppSizes.sp14,
                matchTextDirection: false,
                colorFilter: const ColorFilter.mode(
                  ColorsManager.otpActiveBorder,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSizes.p8),
          InkWell(
            onTap: () async {
              final ok = await RemoteFileActions.download(item.url);
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('error_file_unavailable'.tr())),
                );
              }
            },
            customBorder: const CircleBorder(),
            child: Container(
              width: AppSizes.w(40),
              height: AppSizes.w(40),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: ColorsManager.primary,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                AssetsManager.downloadIcon,
                width: AppSizes.sp16,
                height: AppSizes.sp16,
                matchTextDirection: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LessonNotesTab extends StatelessWidget {
  const LessonNotesTab({
    super.key,
    required this.notes,
    required this.draft,
    required this.onDraftChanged,
    required this.onSave,
    required this.canSave,
  });

  final List<LessonNote> notes;
  final String draft;
  final ValueChanged<String> onDraftChanged;
  final VoidCallback onSave;
  final bool canSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LessonDraftComposer(
          hint: context.tr('lesson_player_note_hint'),
          limitLabel: context.tr('lesson_player_note_limit'),
          actionLabel: context.tr('lesson_player_save_note'),
          draft: draft,
          onDraftChanged: onDraftChanged,
          onSubmit: onSave,
          canSubmit: canSave,
          actionWidth: AppSizes.w(160),
        ),
        SizedBox(height: AppSizes.h16),
        Text(
          context.tr('lesson_player_notes_title'),
          style: StylesManager.languageLabel(colors.onSurface).copyWith(
            fontSize: AppSizes.sp15,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: AppSizes.h12),
        for (var i = 0; i < notes.length; i++) ...[
          if (i > 0) SizedBox(height: AppSizes.h10),
          _NoteCard(note: notes[i]),
        ],
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});

  final LessonNote note;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final body = note.bodyText ?? context.displayText(note.bodyKey!);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            note.timeKey,
            style: StylesManager.subtitleRegular(ColorsManager.otpActiveBorder)
                .copyWith(fontSize: AppSizes.sp11),
          ),
          SizedBox(height: AppSizes.h8),
          Text(
            body,
            style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
              fontSize: AppSizes.sp13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class LessonQaTab extends StatelessWidget {
  const LessonQaTab({
    super.key,
    required this.questions,
    required this.draft,
    required this.onDraftChanged,
    required this.onSend,
    required this.canSend,
  });

  final List<LessonQuestion> questions;
  final String draft;
  final ValueChanged<String> onDraftChanged;
  final VoidCallback onSend;
  final bool canSend;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LessonDraftComposer(
          hint: context.tr('lesson_player_qa_hint'),
          limitLabel: context.tr('lesson_player_note_limit'),
          actionLabel: context.tr('lesson_player_send_question'),
          draft: draft,
          onDraftChanged: onDraftChanged,
          onSubmit: onSend,
          canSubmit: canSend,
        ),
        SizedBox(height: AppSizes.h16),
        Text(
          context.tr('lesson_player_student_questions'),
          style: StylesManager.languageLabel(colors.onSurface).copyWith(
            fontSize: AppSizes.sp15,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: AppSizes.h12),
        for (var i = 0; i < questions.length; i++) ...[
          if (i > 0) SizedBox(height: AppSizes.h10),
          _QuestionCard(item: questions[i]),
        ],
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.item});

  final LessonQuestion item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final hasAnswer = item.answerText.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                name: item.userName,
                imageUrl: item.avatarUrl,
                size: AppSizes.w(32),
              ),
              SizedBox(width: AppSizes.p8),
              Expanded(
                child: Text(
                  item.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (item.timeLabel.isNotEmpty)
                Text(
                  item.timeLabel,
                  style: StylesManager.subtitleRegular(
                    ColorsManager.otpActiveBorder,
                  ).copyWith(fontSize: AppSizes.sp11),
                ),
            ],
          ),
          SizedBox(height: AppSizes.h10),
          Text(
            item.questionText,
            style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
              fontSize: AppSizes.sp13,
              height: 1.45,
            ),
          ),
          SizedBox(height: AppSizes.h10),
          Text(
            context.tr('lesson_player_teacher_answer'),
            style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
              fontSize: AppSizes.sp12,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSizes.h4),
          Text(
            hasAnswer
                ? item.answerText
                : context.tr('lesson_player_teacher_answer_pending'),
            style: StylesManager.subtitleRegular(
              hasAnswer ? colors.onSurface : colors.subtitle,
            ).copyWith(
              fontSize: AppSizes.sp13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
