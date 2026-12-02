import 'package:flutter/material.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';

class SummaryMetricCard extends StatefulWidget {
  final String title;
  final int count;
  final String subtitle;
  final String? badgeText;
  final IconData icon;
  final Color accentColor;
  final Color iconBackground;
  final VoidCallback? onTap;

  const SummaryMetricCard({
    super.key,
    required this.title,
    required this.count,
    required this.subtitle,
    this.badgeText,
    required this.icon,
    required this.accentColor,
    required this.iconBackground,
    this.onTap,
  });

  @override
  State<SummaryMetricCard> createState() => _SummaryMetricCardState();
}

class _SummaryMetricCardState extends State<SummaryMetricCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = _isHovered && widget.onTap != null
        ? widget.accentColor.withValues(alpha: 0.55)
        : AppColors.border;

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: _isHovered && widget.onTap != null
                  ? widget.accentColor.withValues(alpha: 0.09)
                  : const Color(0x06000000),
              blurRadius: _isHovered ? 14 : 6,
              offset: Offset(0, _isHovered ? 4 : 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            hoverColor: widget.accentColor.withValues(alpha: 0.02),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Subtle top color accent bar
                Container(
                  height: 3.5,
                  color: widget.accentColor,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.title,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                  letterSpacing: 0.1,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: widget.iconBackground,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(
                                widget.icon,
                                color: widget.accentColor,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              widget.count.toString(),
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: AppColors.charcoal,
                                letterSpacing: -0.6,
                                height: 1.1,
                              ),
                            ),
                            if (widget.badgeText != null) ...[
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: widget.iconBackground,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  widget.badgeText!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: widget.accentColor,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (widget.onTap != null) ...[
                              const SizedBox(width: 4),
                              AnimatedSlide(
                                duration: const Duration(milliseconds: 160),
                                offset: _isHovered
                                    ? const Offset(0.15, 0)
                                    : Offset.zero,
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: _isHovered
                                      ? widget.accentColor
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
