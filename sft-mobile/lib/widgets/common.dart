import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';

import '../core/layout.dart';
import '../core/format.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/l10n.dart';

/// Eyebrow plus a big condensed title, used at the top of list screens.
class ScreenHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final bool showBack;

  const ScreenHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (showBack && !EmbeddedPane.of(context)) ...[
        const BackCircleButton(),
        const SizedBox(width: 12),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow,
              style: AppText.eyebrow(color: context.colors.tealBright),
            ),
            const SizedBox(height: 2),
            Text(title, style: AppText.display(showBack ? 34 : 40)),
          ],
        ),
      ),
    ],
  );
}

class BackCircleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool onBackdrop;

  const BackCircleButton({super.key, this.onPressed, this.onBackdrop = false});

  @override
  Widget build(BuildContext context) =>
      EmbeddedPane.of(context) ? const SizedBox.shrink() : _button(context);

  Widget _button(BuildContext context) => Material(
    color: onBackdrop ? context.colors.panel : context.colors.surface,
    shape: CircleBorder(
      side: onBackdrop
          ? BorderSide(color: context.colors.outline)
          : BorderSide.none,
    ),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap:
          onPressed ??
          () => context.canPop() ? context.pop() : context.go('/home'),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(
          Icons.chevron_left,
          color: context.colors.text,
          semanticLabel: context.l10n.back,
        ),
      ),
    ),
  );
}

class SearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final bool onBackdrop;

  const SearchField({
    super.key,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.onBackdrop = false,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    textInputAction: TextInputAction.search,
    textCapitalization: TextCapitalization.characters,
    style: AppText.body(15),
    decoration: InputDecoration(
      hintText: hint,
      fillColor: onBackdrop ? context.colors.panel : context.colors.surface,
      prefixIcon: Icon(Icons.search, color: context.colors.textMuted, size: 20),
    ),
  );
}

/// Airline logo on a white disc, falling back to the two-letter code.
class AirlineBadge extends StatelessWidget {
  final String callsign;
  final double size;

  const AirlineBadge({super.key, required this.callsign, this.size = 30});

  @override
  Widget build(BuildContext context) {
    final icao = airlineIcao(callsign);
    final fallback = Center(
      child: Text(
        callsign.length >= 2 ? callsign.substring(0, 2) : callsign,
        style: AppText.body(
          size * 0.36,
          weight: FontWeight.w700,
          color: AppColors.coralOnChalk,
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(color: AppColors.chalk, shape: BoxShape.circle),
      child: icao == null
          ? fallback
          : ClipOval(
              child: CachedNetworkImage(
                imageUrl: airlineLogoUrl(icao),
                fit: BoxFit.contain,
                errorWidget: (_, _, _) => fallback,
                placeholder: (_, _) => fallback,
              ),
            ),
    );
  }
}

/// Small rounded label such as "EN ROUTE" or "VATSIM".
class Tag extends StatelessWidget {
  final String text;
  final Color background;
  final Color? foreground;

  const Tag(
    this.text, {
    super.key,
    this.background = const Color(0x2E2A9D8F),
    this.foreground,
  });

  const Tag.solid(this.text, {super.key})
    : background = AppColors.teal,
      foreground = AppColors.onAccent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: AppText.body(
        11.5,
        weight: FontWeight.w700,
        color: foreground ?? context.colors.tealBright,
      ),
    ),
  );
}

/// "Section title" in condensed caps, with an optional trailing link.
class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(child: Text(title.toUpperCase(), style: AppText.display(24))),
      if (action != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: context.colors.tealBright,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
          child: Text(
            action!,
            style: AppText.body(
              14,
              weight: FontWeight.w600,
              color: context.colors.tealBright,
            ),
          ),
        ),
    ],
  );
}

/// Centered loading, empty and error states.
class StateMessage extends StatelessWidget {
  final String message;
  final IconData icon;
  final VoidCallback? onRetry;

  const StateMessage({
    super.key,
    required this.message,
    this.icon = Icons.radar,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: context.colors.textMuted, size: 36),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.body(
              14,
              color: context.colors.textMuted,
              height: 1.4,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.text,
                side: BorderSide(color: context.colors.outline),
              ),
              child: Text(context.l10n.tryAgain),
            ),
          ],
        ],
      ),
    ),
  );
}

/// The plane-in-the-clouds loader from the previous app, with its
/// "Fetching details" line. Where there isn't room for both (inside a sheet
/// or a short block) only the animation shows, scaled down to fit.
class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final roomy = constraints.maxHeight >= 200;
      final width = roomy
          ? 200.0
          : (constraints.maxHeight * 4 / 3).clamp(80.0, 200.0);
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/lottie/flight_cloud.json',
              width: width,
              frameRate: FrameRate.max,
            ),
            if (roomy)
              Text(
                context.l10n.loaderText,
                style: AppText.body(12, color: context.colors.textMuted),
              ),
          ],
        ),
      );
    },
  );
}

/// Small spaced-out caption above a block, e.g. "METAR".
class Caption extends StatelessWidget {
  final String text;

  const Caption(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: AppText.eyebrow(color: context.colors.textMuted),
  );
}

/// Labelled value used in instrument rows ("Altitude / FL389").
class Readout extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;
  final Widget? trailing;
  final CrossAxisAlignment align;

  const Readout(
    this.label,
    this.value, {
    super.key,
    this.mono = false,
    this.trailing,
    this.align = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: align,
    children: [
      Text(label, style: AppText.body(11, color: context.colors.textMuted)),
      const SizedBox(height: 2),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: mono
                ? AppText.mono(15, weight: FontWeight.w600)
                : AppText.body(15, weight: FontWeight.w600),
          ),
          if (trailing != null) ...[const SizedBox(width: 4), trailing!],
        ],
      ),
    ],
  );
}

/// Section heading with a short coral rule, e.g. "— NETWORK".
class RuleHeading extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const RuleHeading(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(width: 18, height: 2, color: AppColors.coral),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: AppText.display(
              15,
              weight: FontWeight.w600,
              color: context.colors.textSoft,
            ).copyWith(letterSpacing: 1.2),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// List-screen header whose title scrolls away while the search field stays
/// pinned at the top. [art] is a decorative illustration in the top right.
class PinnedSearchHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String hint;
  final ValueChanged<String> onChanged;
  final Widget? art;
  final TextEditingController? controller;

  /// Pinned above the search field, such as a tab switch, [aboveHeight] tall.
  final Widget? above;
  final double aboveHeight;

  const PinnedSearchHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.hint,
    required this.onChanged,
    this.art,
    this.controller,
    this.above,
    this.aboveHeight = 0,
  });

  static const _searchHeight = 68.0;
  static const _titleBlock = 92.0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SliverAppBar(
      pinned: true,
      primary: false,
      automaticallyImplyLeading: false,
      backgroundColor: context.colors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      // When collapsed, the bar covers the status bar plus the search field.
      toolbarHeight: top,
      collapsedHeight: top,
      expandedHeight: top + _titleBlock + _searchHeight + aboveHeight,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            ?art,
            Positioned(
              left: 20,
              right: 20,
              top: top + 16,
              child: ScreenHeader(eyebrow: eyebrow, title: title),
            ),
          ],
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(_searchHeight + aboveHeight),
        child: Column(
          children: [
            if (above != null)
              SizedBox(
                height: aboveHeight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: above,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: SearchField(
                hint: hint,
                onChanged: onChanged,
                controller: controller,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
