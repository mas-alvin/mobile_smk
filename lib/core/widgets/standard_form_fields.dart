import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';

/// Kartu seksi standar untuk halaman Profil & Edit Biodata (Light & Dark Mode).
class StandardFormSectionCard extends StatelessWidget {
  const StandardFormSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.children,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor = isDark
        ? AppColors.hairlineDark
        : AppColors.neutral200.withValues(alpha: 0.72);
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final iconColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: isDark ? const [] : AppSpacing.elevation1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceElevatedDark
                      : AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.h2.copyWith(
                        fontSize: 15,
                        color: titleColor,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: AppTypography.caption.copyWith(color: subColor),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Divider(color: borderColor, height: 1),
          const SizedBox(height: AppSpacing.s16),
          ...children,
        ],
      ),
    );
  }
}

/// Blok input teks standar 1-kolom penuh bergaya lembut (borderless pill-fill
/// saat idle, fokus zamrud halus saat diketik).
class StandardTextFieldBlock extends StatelessWidget {
  const StandardTextFieldBlock({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.maxLines = 1,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.requiredField = false,
    this.onTap,
    this.validator,
    this.helperText,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool enabled;
  final bool readOnly;
  final bool obscureText;
  final bool requiredField;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final fillColor = isDark
        ? AppColors.surfaceElevatedDark
        : const Color(0xFFF0F2F1);
    final focusColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.label.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: labelColor,
                  ),
                ),
              ),
              if (requiredField)
                const Text(
                  ' *',
                  style: TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            enabled: enabled,
            readOnly: readOnly,
            obscureText: obscureText,
            keyboardType: keyboardType,
            maxLines: maxLines,
            onTap: onTap,
            validator: validator,
            style: AppTypography.body.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTypography.body.copyWith(color: subColor),
              helperText: helperText,
              helperStyle: AppTypography.minLabel.copyWith(color: subColor),
              filled: true,
              fillColor: fillColor,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: maxLines > 1 ? 14 : 14,
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(
                      prefixIcon,
                      size: 18,
                      color: isDark
                          ? AppColors.brandAccentYellow
                          : AppColors.brandPrimary,
                    )
                  : null,
              suffixIcon: suffixIcon != null
                  ? Icon(suffixIcon, size: 18, color: subColor)
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: focusColor, width: 1.4),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.danger, width: 1.2),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.danger, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Blok dropdown standar 1-kolom penuh yang seragam dengan `StandardTextFieldBlock`.
class StandardDropdownBlock<T> extends StatelessWidget {
  const StandardDropdownBlock({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.prefixIcon,
    this.enabled = true,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final IconData? prefixIcon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final fillColor = isDark
        ? AppColors.surfaceElevatedDark
        : const Color(0xFFF0F2F1);
    final focusColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: AppTypography.label.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<T>(
            initialValue: value,
            items: items,
            onChanged: enabled ? onChanged : null,
            dropdownColor: isDark ? AppColors.surfaceDark : Colors.white,
            style: AppTypography.body.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: fillColor,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              prefixIcon: prefixIcon != null
                  ? Icon(
                      prefixIcon,
                      size: 18,
                      color: isDark
                          ? AppColors.brandAccentYellow
                          : AppColors.brandPrimary,
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: focusColor, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pemilih Jenis Kelamin standar dengan 2 kartu pilihan yang tegas.
class StandardGenderSelector extends StatelessWidget {
  const StandardGenderSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;

    Widget buildOption(String code, String title, IconData icon, Color tone) {
      final selected = value.toUpperCase() == code;
      final bg = selected
          ? tone.withValues(alpha: isDark ? 0.24 : 0.12)
          : (isDark
              ? AppColors.surfaceElevatedDark
              : const Color(0xFFF0F2F1));
      final border = selected ? tone : Colors.transparent;

      return Expanded(
        child: InkWell(
          onTap: enabled ? () => onChanged(code) : null,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: border,
                width: selected ? 1.5 : 0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected
                      ? tone
                      : (isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.neutral500),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color:
                          selected ? (isDark ? Colors.white : tone) : labelColor,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Jenis Kelamin',
            style: AppTypography.label.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              buildOption(
                'L',
                'Laki-laki',
                Icons.male_rounded,
                AppColors.brandEmerald,
              ),
              const SizedBox(width: AppSpacing.s12),
              buildOption(
                'P',
                'Perempuan',
                Icons.female_rounded,
                const Color(0xFF0E7490),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Baris daftar read-only berstandar rapi untuk data akademik/identitas dari database.
class StandardReadOnlyInfoList extends StatelessWidget {
  const StandardReadOnlyInfoList({
    super.key,
    required this.rows,
  });

  final List<({String label, String value, bool mono})> rows;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final valColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final divColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Divider(color: divColor, height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  rows[i].label,
                  style: AppTypography.caption.copyWith(
                    color: labelColor,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                flex: 3,
                child: Text(
                  rows[i].value.trim().isEmpty ? '-' : rows[i].value,
                  textAlign: TextAlign.end,
                  style: (rows[i].mono ? AppTypography.mono : AppTypography.title)
                      .copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
