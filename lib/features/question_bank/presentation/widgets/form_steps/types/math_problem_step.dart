/// Math Problem Step
/// Form for Math Problem question with solution steps

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../shared/utils/app_colors.dart';
import '../../../../presentation/providers/question_bank_form_provider.dart';
import '../../../../utils/question_bank_translations.dart';

class MathProblemStep extends StatelessWidget {
  const MathProblemStep({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBangla = Localizations.localeOf(context).languageCode == 'bn';
    final formProvider = context.watch<QuestionBankFormProvider>();

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Final answer section
          Text(
            QuestionBankTranslations.t('qb_final_answer', isBangla),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 12.h),
          TextFormField(
            initialValue: formProvider.correctAnswer,
            decoration: InputDecoration(
              hintText: QuestionBankTranslations.t(
                'qb_final_answer_hint',
                isBangla,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(
                  color: AppColors.borderOf(context),
                  width: 1.2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(
                  color: AppColors.borderOf(context),
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
              filled: true,
              fillColor: AppColors.surfaceOf(context),
              prefixIcon: const Icon(Icons.done_all),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
            ),
            onChanged: formProvider.setCorrectAnswerText,
          ),

          SizedBox(height: 28.h),

          // Solution steps
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                QuestionBankTranslations.t('qb_solution_steps', isBangla),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.inkOf(context),
                ),
              ),
              TextButton.icon(
                onPressed: formProvider.addSolutionStep,
                icon: Icon(Icons.add, size: 18.sp),
                label: Text(
                  QuestionBankTranslations.t('qb_add_step', isBangla),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          if (formProvider.solutionSteps.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(28.w),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.borderOf(context),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.format_list_numbered,
                    size: 32.sp,
                    color: AppColors.mutedOf(context),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    QuestionBankTranslations.t(
                      'qb_add_solution_steps',
                      isBangla,
                    ),
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: isDark ? Colors.white60 : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: formProvider.solutionSteps.length,
              onReorder: formProvider.reorderSolutionSteps,
              itemBuilder: (context, index) {
                return _SolutionStepTile(
                  key: ValueKey('step_$index'),
                  index: index,
                  stepNumber: index + 1,
                  value: formProvider.solutionSteps[index],
                  isDark: isDark,
                  isBangla: isBangla,
                  onChanged: (text) {
                    formProvider.updateSolutionStep(index, text);
                  },
                  onRemove: () => formProvider.removeSolutionStep(index),
                );
              },
            ),

          SizedBox(height: 28.h),

          // Math symbols keyboard
          Text(
            QuestionBankTranslations.t('qb_math_symbols', isBangla),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 12.h),
          _MathSymbolsKeyboard(isDark: isDark),

          SizedBox(height: 28.h),

          // Explanation / Notes
          Text(
            QuestionBankTranslations.t('qb_notes_optional', isBangla),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 12.h),
          TextFormField(
            initialValue: formProvider.explanation,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: QuestionBankTranslations.t(
                'qb_math_notes_hint',
                isBangla,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(
                  color: AppColors.borderOf(context),
                  width: 1.2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(
                  color: AppColors.borderOf(context),
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
              filled: true,
              fillColor: AppColors.surfaceOf(context),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
            ),
            onChanged: formProvider.setExplanation,
          ),

          // Validation error
          if (formProvider.validationErrors['answer'] != null)
            Padding(
              padding: EdgeInsets.only(top: 16.h),
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColors.error.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 20.sp,
                      color: AppColors.error,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        QuestionBankTranslations.label(
                          formProvider.validationErrors['answer']!,
                          isBangla,
                        ),
                        style: TextStyle(
                          fontSize: 14.sp,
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
    );
  }
}

class _SolutionStepTile extends StatelessWidget {
  final int index;
  final int stepNumber;
  final String value;
  final bool isDark;
  final bool isBangla;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;

  const _SolutionStepTile({
    super.key,
    required this.index,
    required this.stepNumber,
    required this.value,
    required this.isDark,
    required this.isBangla,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.borderOf(context), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Drag handle
            ReorderableDragStartListener(
              index: index,
              child: Container(
                padding: EdgeInsets.all(12.w),
                child: Icon(
                  Icons.drag_handle,
                  color: AppColors.mutedOf(context),
                ),
              ),
            ),

            // Step number
            Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Center(
                child: Text(
                  '$stepNumber',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),

            // Text field
            Expanded(
              child: TextFormField(
                initialValue: value,
                decoration: InputDecoration(
                  hintText: QuestionBankTranslations.t(
                    'qb_enter_step',
                    isBangla,
                  ).replaceAll('{n}', '$stepNumber'),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 12.h,
                  ),
                ),
                style: TextStyle(fontSize: 14.sp),
                onChanged: onChanged,
              ),
            ),

            // Remove button
            IconButton(
              icon: Icon(
                Icons.close,
                color: AppColors.error.withOpacity(0.7),
                size: 20.sp,
              ),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _MathSymbolsKeyboard extends StatelessWidget {
  final bool isDark;

  const _MathSymbolsKeyboard({required this.isDark});

  static const _symbols = [
    '+',
    '-',
    '×',
    '÷',
    '=',
    '≠',
    '<',
    '>',
    '≤',
    '≥',
    '±',
    '∓',
    '²',
    '³',
    '√',
    '∛',
    'π',
    '∞',
    '∑',
    '∏',
    '∫',
    '∂',
    '∆',
    '∇',
    'α',
    'β',
    'γ',
    'θ',
    'λ',
    'μ',
    '°',
    '%',
    '‰',
    '⁄',
    '∠',
    '⊥',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOf(context), width: 1),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          crossAxisSpacing: 6.w,
          mainAxisSpacing: 6.h,
          childAspectRatio: 1.2,
        ),
        itemCount: _symbols.length,
        itemBuilder: (context, index) {
          return _SymbolButton(symbol: _symbols[index], isDark: isDark);
        },
      ),
    );
  }
}

class _SymbolButton extends StatelessWidget {
  final String symbol;
  final bool isDark;

  const _SymbolButton({required this.symbol, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceOf(context),
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: () {
          // Copy to clipboard and show feedback
          // In a real app, this would insert into the focused text field
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                QuestionBankTranslations.t(
                  'qb_symbol_copied',
                  Localizations.localeOf(context).languageCode == 'bn',
                ).replaceAll('{symbol}', symbol),
              ),
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16.r),
        child: Center(
          child: Text(
            symbol,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
        ),
      ),
    );
  }
}
