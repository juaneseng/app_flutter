import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/fleet_palette.dart';
import 'fleet_illustrations.dart';

class FleetFormScaffold extends StatelessWidget {
  const FleetFormScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.heroColor,
    required this.heroAccent,
    required this.children,
    required this.bottomBar,
    this.headerCard,
    this.onRefresh,
    this.headerTrailing,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color heroColor;
  final Color heroAccent;
  final List<Widget> children;
  final Widget bottomBar;
  final Widget? headerCard;
  final Widget? headerTrailing;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scrollView = ListView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.zero,
      children: [
        _HeroHeader(
          title: title,
          subtitle: subtitle,
          icon: icon,
          heroColor: heroColor,
          heroAccent: heroAccent,
          trailing: headerTrailing,
        ),
        if (headerCard != null)
          Transform.translate(
            offset: const Offset(0, -34),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: headerCard,
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(18, headerCard == null ? 22 : 0, 18, 18),
          child: Column(children: children),
        ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: FleetPalette.snow,
        body: Column(
          children: [
            Expanded(
              child: onRefresh == null
                  ? scrollView
                  : RefreshIndicator(
                      color: heroColor,
                      backgroundColor: FleetPalette.white,
                      onRefresh: onRefresh!,
                      child: scrollView,
                    ),
            ),
            bottomBar,
          ],
        ),
      ),
    );
  }
}

class FleetSectionCard extends StatelessWidget {
  const FleetSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.padding,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: padding ?? const EdgeInsets.all(18),
      decoration: FleetDecor.whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: FleetText.cardTitle),
                    if (subtitle != null) ...[
                      const SizedBox(height: 6),
                      Text(subtitle!, style: FleetText.bodyMuted),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class FleetActionBar extends StatelessWidget {
  const FleetActionBar({
    super.key,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.primaryColor,
    required this.onPrimary,
    this.onSecondary,
    this.secondaryLabel = 'Volver',
    this.loading = false,
    this.primaryEnabled = true,
  });

  final String primaryLabel;
  final IconData primaryIcon;
  final Color primaryColor;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;
  final String secondaryLabel;
  final bool loading;
  final bool primaryEnabled;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        decoration: const BoxDecoration(
          color: FleetPalette.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Color(0x140F2A63),
              blurRadius: 24,
              offset: Offset(0, -8),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 58,
                child: OutlinedButton(
                  onPressed: onSecondary,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: FleetPalette.line),
                    foregroundColor: FleetPalette.ink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    secondaryLabel,
                    style: FleetText.body.copyWith(fontSize: 15),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 58,
                child: ElevatedButton(
                  onPressed: (!primaryEnabled || loading) ? null : onPrimary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: FleetPalette.white,
                    disabledBackgroundColor: FleetPalette.soft.withValues(
                      alpha: 0.3,
                    ),
                    disabledForegroundColor: FleetPalette.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: AppDuration.fast,
                    child: loading
                        ? const SizedBox(
                            key: ValueKey('loading'),
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: FleetPalette.white,
                            ),
                          )
                        : Row(
                            key: const ValueKey('label'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(primaryIcon, size: 20),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  primaryLabel,
                                  overflow: TextOverflow.ellipsis,
                                  style: FleetText.button.copyWith(
                                    fontSize: 16,
                                    color: FleetPalette.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FleetStatChip extends StatelessWidget {
  const FleetStatChip({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.background,
    this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: FleetText.overline.copyWith(color: color)),
              const SizedBox(height: 2),
              Text(value, style: FleetText.body.copyWith(color: color)),
            ],
          ),
        ],
      ),
    );
  }
}

class FleetBadge extends StatelessWidget {
  const FleetBadge({
    super.key,
    required this.text,
    required this.color,
    required this.background,
  });

  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: FleetText.caption.copyWith(color: color)),
    );
  }
}

InputDecoration fleetInputDecoration({
  required String hint,
  IconData? icon,
  Widget? suffix,
  String? helper,
}) {
  return InputDecoration(
    hintText: hint,
    helperText: helper,
    helperStyle: FleetText.caption.copyWith(color: FleetPalette.soft),
    filled: true,
    fillColor: FleetPalette.panel,
    prefixIcon: icon == null
        ? null
        : Icon(icon, color: FleetPalette.muted, size: 20),
    suffixIcon: suffix,
    hintStyle: FleetText.bodyMuted.copyWith(color: FleetPalette.soft),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: FleetPalette.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: FleetPalette.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: FleetPalette.blue700, width: 1.6),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: AppColors.danger, width: 1.8),
    ),
  );
}

class FleetFieldLabel extends StatelessWidget {
  const FleetFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: FleetText.caption.copyWith(color: FleetPalette.muted),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.heroColor,
    required this.heroAccent,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color heroColor;
  final Color heroAccent;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 74),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [heroColor, heroAccent],
        ),
      ),
      child: Stack(
        children: [
          FleetActionBackdrop(color: heroAccent),
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _HeaderButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    if (trailing != null) ...[trailing!],
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: FleetText.hero.copyWith(fontSize: 32),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            subtitle,
                            style: FleetText.heroBody.copyWith(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Icon(icon, color: FleetPalette.white, size: 38),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(icon, color: FleetPalette.white, size: 20),
        ),
      ),
    );
  }
}
