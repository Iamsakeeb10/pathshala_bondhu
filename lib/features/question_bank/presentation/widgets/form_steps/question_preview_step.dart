/// Question Preview Step
/// Final preview of the question before submission

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../shared/localization/ui_message_localizer.dart';
import '../../../../../shared/utils/app_colors.dart';
import '../../../data/models/question_model.dart';
import '../../../utils/question_bank_translations.dart';
import '../../../utils/question_type_icons.dart';
import '../../providers/question_bank_form_provider.dart';

class QuestionPreviewStep extends StatefulWidget {
  const QuestionPreviewStep({super.key});

  @override
  State<QuestionPreviewStep> createState() => _QuestionPreviewStepState();
}

class _QuestionPreviewStepState extends State<QuestionPreviewStep> {
  bool _showAnswers = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBangla = Localizations.localeOf(context).languageCode == 'bn';
    final formProvider = context.watch<QuestionBankFormProvider>();

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.preview_outlined,
                size: 24.sp,
                color: AppColors.primary,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  QuestionBankTranslations.t('qb_question_preview', isBangla),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ),
              // Show/Hide answers toggle
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _showAnswers = !_showAnswers;
                  });
                },
                icon: Icon(
                  _showAnswers ? Icons.visibility_off : Icons.visibility,
                  size: 18.sp,
                ),
                label: Text(
                  _showAnswers
                      ? QuestionBankTranslations.t('qb_hide_answers', isBangla)
                      : QuestionBankTranslations.t('qb_show_answers', isBangla),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Question type badge
          if (formProvider.selectedType != null) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: QuestionTypeIcons.getColor(
                  formProvider.selectedType!,
                ).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    QuestionTypeIcons.getIcon(formProvider.selectedType!),
                    size: 16.sp,
                    color: QuestionTypeIcons.getColor(
                      formProvider.selectedType!,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    formProvider.selectedType!.getDisplayName(isBangla),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: QuestionTypeIcons.getColor(
                        formProvider.selectedType!,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
          ],

          // Metadata row
          _buildMetadataRow(formProvider, isDark, isBangla),
          SizedBox(height: 16.h),

          // Question card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.borderOf(context)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question text
                Text(
                  formProvider.questionText.isEmpty
                      ? QuestionBankTranslations.t(
                          'qb_no_question_text',
                          isBangla,
                        )
                      : formProvider.questionText,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.inkOf(context),
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 16.h),

                // Type-specific content
                _buildTypeSpecificContent(formProvider, isDark, isBangla),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Explanation section (if available)
          if (formProvider.explanation.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 18.sp,
                        color: AppColors.info,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        QuestionBankTranslations.t(
                          'qb_explanation_guidelines',
                          isBangla,
                        ),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.info,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    formProvider.explanation,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.mutedOf(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Validation summary
          if (formProvider.validationErrors.isNotEmpty) ...[
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber,
                        size: 18.sp,
                        color: AppColors.error,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        QuestionBankTranslations.t('qb_incomplete', isBangla),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  ...formProvider.validationErrors.values.map(
                    (error) => Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: AppColors.error)),
                          Expanded(
                            child: Text(
                              QuestionBankTranslations.label(error, isBangla),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetadataRow(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        if (formProvider.selectedClass != null)
          _MetadataChip(
            icon: Icons.school_outlined,
            label: localizeFallbackName(
              context,
              formProvider.selectedClass!.name,
            ),
            isDark: isDark,
          ),
        if (formProvider.selectedSubject != null)
          _MetadataChip(
            icon: Icons.book_outlined,
            label: localizeFallbackName(
              context,
              formProvider.selectedSubject!.name,
            ),
            isDark: isDark,
          ),
        if (formProvider.marks > 0)
          _MetadataChip(
            icon: Icons.stars_outlined,
            label:
                '${formProvider.marks} ${QuestionBankTranslations.t('qb_marks_label', isBangla)}',
            isDark: isDark,
          ),
      ],
    );
  }

  Widget _buildTypeSpecificContent(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    if (formProvider.selectedType == null) {
      return const SizedBox.shrink();
    }

    switch (formProvider.selectedType!) {
      case QuestionType.mcq:
        return _buildMCQPreview(formProvider, isDark, isBangla);
      case QuestionType.trueFalse:
        return _buildTrueFalsePreview(formProvider, isDark, isBangla);
      case QuestionType.shortAnswer:
        return _buildShortAnswerPreview(formProvider, isDark, isBangla);
      case QuestionType.essay:
        return _buildEssayPreview(formProvider, isDark, isBangla);
      case QuestionType.matching:
        return _buildMatchingPreview(formProvider, isDark, isBangla);
      case QuestionType.fillBlank:
        return _buildFillBlankPreview(formProvider, isDark, isBangla);
      case QuestionType.mathProblem:
        return _buildMathPreview(formProvider, isDark, isBangla);
      case QuestionType.creative:
        return _buildCreativePreview(formProvider, isDark, isBangla);
    }
  }

  Widget _buildMCQPreview(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    return Column(
      children: formProvider.options.asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        final label = String.fromCharCode(65 + index);
        final isCorrect = option.isCorrect;

        return Container(
          margin: EdgeInsets.only(bottom: 8.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: _showAnswers && isCorrect
                ? AppColors.success.withOpacity(0.1)
                : (AppColors.surfaceOf(context)),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: _showAnswers && isCorrect
                  ? AppColors.success
                  : (AppColors.borderOf(context)),
              width: _showAnswers && isCorrect ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: _showAnswers && isCorrect
                      ? AppColors.success
                      : AppColors.borderOf(context),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: _showAnswers && isCorrect
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  option.text.isEmpty
                      ? QuestionBankTranslations.t(
                          'qb_option_label',
                          isBangla,
                        ).replaceAll('{label}', label)
                      : option.text,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ),
              if (_showAnswers && isCorrect)
                Icon(Icons.check_circle, size: 20.sp, color: AppColors.success),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTrueFalsePreview(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    final isTrue = formProvider.correctAnswer == 'true';
    final isFalse = formProvider.correctAnswer == 'false';

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: _showAnswers && isTrue
                  ? AppColors.success.withOpacity(0.15)
                  : (AppColors.surfaceOf(context)),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: _showAnswers && isTrue
                    ? AppColors.success
                    : (AppColors.borderOf(context)),
                width: _showAnswers && isTrue ? 2 : 1,
              ),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: _showAnswers && isTrue
                        ? AppColors.success
                        : (AppColors.mutedOf(context)),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    QuestionBankTranslations.t('qb_true', isBangla),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: _showAnswers && isTrue
                          ? AppColors.success
                          : (AppColors.inkOf(context)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: _showAnswers && isFalse
                  ? AppColors.error.withOpacity(0.15)
                  : (AppColors.surfaceOf(context)),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: _showAnswers && isFalse
                    ? AppColors.error
                    : (AppColors.borderOf(context)),
                width: _showAnswers && isFalse ? 2 : 1,
              ),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cancel,
                    color: _showAnswers && isFalse
                        ? AppColors.error
                        : (AppColors.mutedOf(context)),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    QuestionBankTranslations.t('qb_false', isBangla),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: _showAnswers && isFalse
                          ? AppColors.error
                          : (AppColors.inkOf(context)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShortAnswerPreview(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 80.h,
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          padding: EdgeInsets.all(12.w),
          child: Text(
            QuestionBankTranslations.t('qb_write_answer', isBangla),
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        if (_showAnswers && formProvider.correctAnswer.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  QuestionBankTranslations.t(
                    'qb_expected_answer_colon',
                    isBangla,
                  ),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  formProvider.correctAnswer,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEssayPreview(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (formProvider.wordLimit != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.text_fields, size: 16.sp, color: AppColors.primary),
                SizedBox(width: 8.w),
                Text(
                  QuestionBankTranslations.t(
                    'qb_word_limit_value',
                    isBangla,
                  ).replaceAll('{count}', '${formProvider.wordLimit}'),
                  style: TextStyle(fontSize: 13.sp, color: AppColors.primary),
                ),
              ],
            ),
          ),
        SizedBox(height: 12.h),
        Container(
          width: double.infinity,
          height: 120.h,
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          padding: EdgeInsets.all(12.w),
          child: Text(
            QuestionBankTranslations.t('qb_write_essay', isBangla),
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMatchingPreview(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    if (formProvider.matchingPairs.isEmpty) {
      return Text(
        QuestionBankTranslations.t('qb_no_pairs', isBangla),
        style: TextStyle(
          fontSize: 13.sp,
          color: isDark ? Colors.white60 : AppColors.textSecondary,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Center(
                  child: Text(
                    QuestionBankTranslations.t('qb_column_a', isBangla),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 24.w),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Center(
                  child: Text(
                    QuestionBankTranslations.t('qb_column_b', isBangla),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ...formProvider.matchingPairs.asMap().entries.map((entry) {
          final index = entry.key;
          final pair = entry.value;
          final label = String.fromCharCode(65 + index);

          return Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22.w,
                          height: 22.w,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Center(
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            pair['left'] ?? '',
                            style: TextStyle(fontSize: 13.sp),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Icon(
                    _showAnswers ? Icons.arrow_forward : Icons.help_outline,
                    size: 16.sp,
                    color: _showAnswers
                        ? AppColors.success
                        : AppColors.mutedOf(context),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(6.r),
                      border: _showAnswers
                          ? Border.all(color: AppColors.success, width: 2)
                          : null,
                    ),
                    child: Text(
                      _showAnswers
                          ? (pair['right'] ?? '')
                          : '${index + 1}. ___',
                      style: TextStyle(fontSize: 13.sp),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFillBlankPreview(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_showAnswers && formProvider.blankAnswers.isNotEmpty) ...[
          Text(
            QuestionBankTranslations.t('qb_answers_colon', isBangla),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.success,
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: formProvider.blankAnswers.asMap().entries.map((entry) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.success),
                ),
                child: Text(
                  '[${entry.key + 1}] ${entry.value}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ] else
          Text(
            QuestionBankTranslations.t('qb_fill_blanks', isBangla),
            style: TextStyle(
              fontSize: 13.sp,
              color: isDark ? Colors.white60 : AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }

  Widget _buildMathPreview(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (formProvider.solutionSteps.isNotEmpty && _showAnswers) ...[
          Text(
            QuestionBankTranslations.t('qb_solution_steps_colon', isBangla),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 8.h),
          ...formProvider.solutionSteps.asMap().entries.map((entry) {
            return Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22.w,
                    height: 22.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Center(
                      child: Text(
                        '${entry.key + 1}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: 12.h),
        ],
        if (formProvider.correctAnswer.isNotEmpty && _showAnswers)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.success),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, size: 20.sp, color: AppColors.success),
                SizedBox(width: 8.w),
                Text(
                  '${QuestionBankTranslations.t('qb_answer_colon', isBangla)}: ${formProvider.correctAnswer}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCreativePreview(
    QuestionBankFormProvider formProvider,
    bool isDark,
    bool isBangla,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (formProvider.stimulus.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  QuestionBankTranslations.t('qb_stimulus_colon', isBangla),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  formProvider.stimulus,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.inkOf(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
        ],
        if (formProvider.subQuestions.isNotEmpty) ...[
          Text(
            QuestionBankTranslations.t('qb_subquestions_colon', isBangla),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 8.h),
          ...formProvider.subQuestions.asMap().entries.map((entry) {
            final index = entry.key;
            final subQ = entry.value;
            final label = isBangla
                ? ['ক', 'খ', 'গ', 'ঘ', 'ঙ', 'চ'][index % 6]
                : ['a', 'b', 'c', 'd', 'e', 'f'][index % 6];

            return Container(
              margin: EdgeInsets.only(bottom: 8.h),
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28.w,
                    height: 28.w,
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Center(
                      child: Text(
                        '($label)',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subQ['text'] ?? '',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: isDark
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '${subQ['marks'] ?? 0} ${QuestionBankTranslations.t('qb_marks_label', isBangla)}',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _MetadataChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;

  const _MetadataChip({
    required this.icon,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: AppColors.mutedOf(context)),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
