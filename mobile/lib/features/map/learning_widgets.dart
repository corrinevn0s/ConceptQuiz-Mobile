import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LearningColors {
  const LearningColors(this.dark);

  factory LearningColors.of(BuildContext context) =>
      LearningColors(Theme.of(context).brightness == Brightness.dark);

  final bool dark;

  Color get background =>
      dark ? const Color(0xFF1D1F22) : const Color(0xFFF5F5EF);
  Color get surface => dark ? const Color(0xFF303231) : const Color(0xFFFFFFFF);
  Color get mutedSurface =>
      dark ? const Color(0xFF3B3D40) : const Color(0xFFEDEEE8);
  Color get border => dark ? const Color(0xFF515558) : const Color(0xFFDEDFD8);
  Color get text => dark ? const Color(0xFFF5F6F6) : const Color(0xFF212322);
  Color get secondary =>
      dark ? const Color(0xFFBFC4C5) : const Color(0xFF505653);
  Color get accent => dark ? const Color(0xFF31D1CF) : const Color(0xFF007779);
  Color get accentSurface =>
      dark ? const Color(0xFF234849) : const Color(0xFFE6F5F2);
  Color get button => dark ? const Color(0xFF00C0C3) : const Color(0xFF15535B);
  Color get onButton => dark ? const Color(0xFF122727) : Colors.white;
  Color get selectedChip => dark ? accent : text;
  Color get onSelectedChip => dark ? onButton : Colors.white;
}

class LearningScaffold extends StatelessWidget {
  const LearningScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.headerTrailing,
    required this.body,
    this.footer,
    this.footerBottomPadding = 20,
    this.bottomNavigationBar,
  });

  final String title;
  final String? subtitle;
  final Widget? headerTrailing;
  final Widget body;
  final Widget? footer;
  final double footerBottomPadding;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final Widget pattern = Image.asset(
      'assets/images/learning_background_light.png',
      fit: BoxFit.fill,
      excludeFromSemantics: true,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: colors.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (colors.dark)
                  ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      -.60,
                      0,
                      0,
                      0,
                      182,
                      0,
                      -.60,
                      0,
                      0,
                      184,
                      0,
                      0,
                      -.60,
                      0,
                      187,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ]),
                    child: pattern,
                  )
                else
                  pattern,
                SafeArea(
                  bottom: bottomNavigationBar == null,
                  child: DefaultTextStyle(
                    style: Theme.of(context).textTheme.bodyMedium!
                        .copyWith(color: colors.text),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                          child: Row(
                            children: [
                              if (Navigator.canPop(context)) ...[
                                LearningIconButton(
                                  onPressed: () => Navigator.maybePop(context),
                                  tooltip: 'Назад',
                                  icon: Icons.arrow_back_rounded,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    if (subtitle != null)
                                      Text(
                                        subtitle!,
                                        style: TextStyle(
                                          color: colors.secondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (headerTrailing != null) ...[
                                const SizedBox(width: 8),
                                headerTrailing!,
                              ],
                            ],
                          ),
                        ),
                        Expanded(child: body),
                        if (footer != null)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              16,
                              12,
                              16,
                              footerBottomPadding,
                            ),
                            child: footer,
                          ),
                        if (bottomNavigationBar != null) bottomNavigationBar!,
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

class LearningIconButton extends StatelessWidget {
  const LearningIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    return SizedBox.square(
      dimension: 40,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        style: IconButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: colors.surface,
          foregroundColor: colors.text,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: colors.dark
                ? BorderSide(color: colors.border)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class LearningButton extends StatelessWidget {
  const LearningButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    final button = FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: secondary
            ? (colors.dark ? colors.mutedSurface : Colors.transparent)
            : colors.button,
        foregroundColor: secondary ? colors.text : colors.onButton,
        disabledBackgroundColor: colors.dark
            ? colors.mutedSurface
            : Colors.transparent,
        disabledForegroundColor: colors.secondary,
        minimumSize: const Size.fromHeight(52),
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: shape,
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontWeight: FontWeight.w700, fontSize: 15),
      ),
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
    if (!colors.dark || secondary || onPressed == null) return button;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: [
          BoxShadow(
            color: colors.button.withAlpha(75),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: button,
    );
  }
}

class LearningProgress extends StatelessWidget {
  const LearningProgress({
    super.key,
    required this.percent,
    required this.label,
    this.height = 6,
  });

  final int percent;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    return LinearProgressIndicator(
      value: percent / 100,
      minHeight: height,
      borderRadius: BorderRadius.circular(8),
      color: colors.accent,
      backgroundColor: colors.mutedSurface,
      semanticsLabel: label,
      semanticsValue: '$percent%',
    );
  }
}

class LearningBadge extends StatelessWidget {
  const LearningBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.mutedSurface,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
      ),
    );
  }
}

class LearningChoices<T> extends StatelessWidget {
  const LearningChoices({
    super.key,
    required this.options,
    required this.selected,
    required this.labelFor,
    required this.onChanged,
  });

  final List<T> options;
  final T selected;
  final String Function(T) labelFor;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(labelFor(option)),
            selected: option == selected,
            showCheckmark: false,
            onSelected: (_) => onChanged(option),
            selectedColor: colors.selectedChip,
            backgroundColor: colors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: BorderSide(color: colors.border),
            labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: option == selected ? colors.onSelectedChip : colors.text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

String learningCount(int count, String one, String few, String many) {
  final lastTwo = count % 100;
  if (lastTwo >= 11 && lastTwo <= 14) return '$count $many';
  return switch (count % 10) {
    1 => '$count $one',
    2 || 3 || 4 => '$count $few',
    _ => '$count $many',
  };
}
