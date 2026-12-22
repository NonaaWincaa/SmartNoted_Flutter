import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../cloud/domain/cloud_file_model.dart';

String adminInitials(String? name) {
  final words = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
  return '${words[0][0]}${words[1][0]}'.toUpperCase();
}

String adminFormatNumber(num value, {int decimals = 0, bool isEn = false}) {
  final fixed = value.toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final intPart = parts[0].replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}${isEn ? ',' : '.'}',
  );
  if (parts.length == 1) return intPart;
  return '$intPart${isEn ? '.' : ','}${parts[1]}';
}

String adminFormatStorage(int bytes, {bool isEn = false}) =>
    CloudFileModel.formatBytes(bytes, isEn: isEn);

String adminFormatDateTime(String? iso, {bool isEn = false}) {
  if (iso == null || iso.isEmpty) return '-';
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return '-';
  const monthsId = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  const monthsEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final m = (isEn ? monthsEn : monthsId)[dt.month - 1];
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '${dt.day} $m ${dt.year}, $hh.$mm';
}

String adminFormatRelative(String? iso, {bool isEn = false}) {
  if (iso == null || iso.isEmpty) return isEn ? 'Never' : 'Belum pernah';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return isEn ? 'Never' : 'Belum pernah';
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 5) return isEn ? 'Active now' : 'Baru saja';
  if (diff.inMinutes < 60) {
    return isEn ? '${diff.inMinutes}m ago' : '${diff.inMinutes} mnt';
  }
  if (diff.inHours < 24) {
    return isEn ? '${diff.inHours}h' : '${diff.inHours} jam';
  }
  if (diff.inDays == 1) return isEn ? 'Yesterday' : 'Kemarin';
  if (diff.inDays < 30) {
    return isEn ? '${diff.inDays}d' : '${diff.inDays} hari';
  }
  return '${dt.day}/${dt.month}/${dt.year}';
}

bool adminIsRecentlyActive(String? iso) {
  if (iso == null || iso.isEmpty) return false;
  final dt = DateTime.tryParse(iso);
  if (dt == null) return false;
  return DateTime.now().difference(dt).inMinutes < 5;
}

class AdminPill extends StatelessWidget {
  const AdminPill({
    super.key,
    required this.label,
    required this.bg,
    required this.fg,
    this.icon,
    this.dotColor,
    this.borderColor,
  });

  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;
  final Color? dotColor;
  final Color? borderColor;

  factory AdminPill.info(String label, {IconData? icon}) => AdminPill(
    label: label,
    bg: AppColors.blue100,
    fg: AppColors.blue600,
    icon: icon,
  );

  factory AdminPill.success(String label, {Color? dotColor}) => AdminPill(
    label: label,
    bg: AppColors.mintNotifSoft,
    fg: AppColors.mintNotifInk,
    dotColor: dotColor,
  );

  factory AdminPill.warning(String label, {IconData? icon}) => AdminPill(
    label: label,
    bg: AppColors.amberNotifSoft,
    fg: AppColors.amberNotifInk,
    icon: icon,
  );

  factory AdminPill.danger(String label, {IconData? icon}) => AdminPill(
    label: label,
    bg: AppColors.coralNotifSoft,
    fg: AppColors.coralNotifInk,
    icon: icon,
  );

  factory AdminPill.muted(String label, {Color? dotColor}) => AdminPill(
    label: label,
    bg: AppColors.systemSoft,
    fg: AppColors.muted,
    dotColor: dotColor,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillAll,
        border: Border.all(
          color: borderColor ?? fg.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: fg,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminFilterChip extends StatelessWidget {
  const AdminFilterChip({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.activeBg = AppColors.navy800,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color activeBg;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.pillAll,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? activeBg : AppColors.surface,
          borderRadius: AppRadius.pillAll,
          border: Border.all(
            color: active ? activeBg : AppColors.lineStrong,
            width: 1.8,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          softWrap: true,
          style: AppTextStyles.label.copyWith(
            fontSize: 13,
            color: active ? AppColors.surface : AppColors.navy900,
          ),
        ),
      ),
    );
  }
}

class AdminPaginationBar extends StatelessWidget {
  const AdminPaginationBar({
    super.key,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.itemLabel,
    required this.onPageChange,
    this.isEn = false,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String itemLabel;
  final ValueChanged<int> onPageChange;
  final bool isEn;

  @override
  Widget build(BuildContext context) {
    final start = total == 0 ? 0 : ((currentPage - 1) * perPage) + 1;
    final end = (currentPage * perPage).clamp(0, total);
    final infoText = isEn
        ? 'Showing $start–$end of $total $itemLabel (Page $currentPage of $lastPage)'
        : 'Menampilkan $start–$end dari $total $itemLabel (Halaman $currentPage dari $lastPage)';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line, width: 1.5)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          Text(
            infoText,
            style: AppTextStyles.caption.copyWith(color: AppColors.muted),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                size: AppButtonSize.sm,
                variant: AppButtonVariant.secondary,
                icon: RemixIcons.arrowLeftSLine,
                onPressed: currentPage > 1
                    ? () => onPageChange(currentPage - 1)
                    : null,
                child: Text(isEn ? 'Prev' : 'Sebelumnya'),
              ),
              const SizedBox(width: 8),
              AppButton(
                size: AppButtonSize.sm,
                variant: AppButtonVariant.secondary,
                onPressed: currentPage < lastPage
                    ? () => onPageChange(currentPage + 1)
                    : null,
                child: Text(isEn ? 'Next' : 'Berikutnya'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AdminErrorBox extends StatelessWidget {
  const AdminErrorBox({
    super.key,
    required this.message,
    required this.onRetry,
    this.isEn = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool isEn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.coralNotifSoft,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: AppColors.coral500, width: 2),
      ),
      child: Row(
        children: [
          const Icon(
            RemixIcons.errorWarningLine,
            color: AppColors.coralNotifInk,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.label.copyWith(
                color: AppColors.coralNotifInk,
                fontSize: 13.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          AppButton(
            size: AppButtonSize.sm,
            variant: AppButtonVariant.secondary,
            onPressed: onRetry,
            child: Text(isEn ? 'Retry' : 'Coba lagi'),
          ),
        ],
      ),
    );
  }
}

class AdminAvatar extends StatelessWidget {
  const AdminAvatar({super.key, required this.name, this.size = 36});

  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.blue100,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.lineStrong, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        adminInitials(name),
        style: AppTextStyles.caption.copyWith(
          color: AppColors.blue600,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
