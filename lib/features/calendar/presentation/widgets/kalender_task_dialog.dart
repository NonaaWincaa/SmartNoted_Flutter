import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/kalender_task_model.dart';

class KalenderTaskFormResult {
  const KalenderTaskFormResult({
    required this.title,
    required this.date,
    this.time,
    required this.priority,
    this.note,
  });

  final String title;
  final String date;
  final String? time;
  final String priority;
  final String? note;
}

class KalenderTaskDialog extends StatefulWidget {
  const KalenderTaskDialog({
    super.key,
    required this.t,
    this.initialTask,
    this.initialDateIso,
  });

  final AppStrings t;
  final KalenderTaskModel? initialTask;
  final String? initialDateIso;

  static Future<KalenderTaskFormResult?> show(
    BuildContext context, {
    required AppStrings t,
    KalenderTaskModel? initialTask,
    String? initialDateIso,
  }) {
    return showDialog<KalenderTaskFormResult>(
      context: context,
      barrierColor: AppColors.modalBackdrop,
      builder: (_) => KalenderTaskDialog(
        t: t,
        initialTask: initialTask,
        initialDateIso: initialDateIso,
      ),
    );
  }

  @override
  State<KalenderTaskDialog> createState() => _KalenderTaskDialogState();
}

class _KalenderTaskDialogState extends State<KalenderTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _timeCtrl;
  late final TextEditingController _noteCtrl;
  late String _priority;

  @override
  void initState() {
    super.initState();
    final task = widget.initialTask;
    final defaultIso = widget.initialDateIso ??
        KalenderTaskModel.formatIsoDate(DateTime.now());
    _titleCtrl = TextEditingController(text: task?.title ?? '');
    _dateCtrl = TextEditingController(text: task?.date ?? defaultIso);
    _timeCtrl = TextEditingController(text: task?.time ?? '');
    _noteCtrl = TextEditingController(text: task?.note ?? '');
    _priority = task?.priority ?? 'medium';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initial =
        DateTime.tryParse(_dateCtrl.text.trim()) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      _dateCtrl.text = KalenderTaskModel.formatIsoDate(picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && mounted) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      _timeCtrl.text = '$hh:$mm';
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      KalenderTaskFormResult(
        title: _titleCtrl.text.trim(),
        date: _dateCtrl.text.trim(),
        time: _timeCtrl.text.trim().isEmpty ? null : _timeCtrl.text.trim(),
        priority: _priority,
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.t.isEn;
    final isEdit = widget.initialTask != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: AppCard(
          padding: AppCardPadding.lg,
          borderColor: AppColors.coral500,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        RemixIcons.calendarEventLine,
                        color: AppColors.coral500,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isEdit
                              ? (isEn ? 'Edit Task' : 'Edit Tugas')
                              : (isEn ? 'New Task' : 'Tambah Tugas Baru'),
                          style: AppTextStyles.displaySm,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(RemixIcons.closeLine),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _titleCtrl,
                    label: isEn ? 'Task Title' : 'Judul Tugas',
                    hintText: isEn
                        ? 'e.g. Submit Calculus Assignment'
                        : 'Contoh: Kumpul Tugas Kalkulus',
                    prefixIcon: RemixIcons.fileTextLine,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return isEn
                            ? 'Title is required'
                            : 'Judul tugas wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: GestureDetector(
                          onTap: _pickDate,
                          child: AbsorbPointer(
                            child: AppTextField(
                              controller: _dateCtrl,
                              label: isEn ? 'Date' : 'Tanggal',
                              hintText: 'YYYY-MM-DD',
                              prefixIcon: RemixIcons.calendarLine,
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return isEn
                                      ? 'Date is required'
                                      : 'Tanggal wajib diisi';
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 4,
                        child: GestureDetector(
                          onTap: _pickTime,
                          child: AbsorbPointer(
                            child: AppTextField(
                              controller: _timeCtrl,
                              label: isEn ? 'Time (opt)' : 'Jam (opsional)',
                              hintText: 'HH:mm',
                              prefixIcon: RemixIcons.timeLine,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isEn ? 'Priority' : 'Prioritas',
                    style:
                        AppTextStyles.label.copyWith(color: AppColors.navy900),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final p in [
                        (key: 'high', label: isEn ? 'High' : 'Tinggi'),
                        (key: 'medium', label: isEn ? 'Medium' : 'Sedang'),
                        (key: 'low', label: isEn ? 'Low' : 'Rendah'),
                      ])
                        ChoiceChip(
                          label: Text(p.label),
                          selected: _priority == p.key,
                          onSelected: (_) =>
                              setState(() => _priority = p.key),
                          selectedColor: AppColors.coralSoft,
                          labelStyle: AppTextStyles.small.copyWith(
                            fontWeight: FontWeight.w600,
                            color: _priority == p.key
                                ? AppColors.coral500
                                : AppColors.navy800,
                          ),
                          side: BorderSide(
                            color: _priority == p.key
                                ? AppColors.coral500
                                : AppColors.lineStrong,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _noteCtrl,
                    label: isEn ? 'Notes (optional)' : 'Catatan (opsional)',
                    hintText: isEn
                        ? 'Additional details or links...'
                        : 'Detail tambahan, materi, atau catatan...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppButton(
                        variant: AppButtonVariant.secondary,
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(isEn ? 'Cancel' : 'Batal'),
                      ),
                      const SizedBox(width: 10),
                      AppButton(
                        icon: RemixIcons.checkLine,
                        onPressed: _submit,
                        child: Text(
                          isEdit
                              ? (isEn ? 'Save Changes' : 'Simpan Perubahan')
                              : (isEn ? 'Add Task' : 'Simpan Tugas'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
