import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../i18n/strings.g.dart';
import '../../models/old_school.dart';
import '../../services/image_cache_service.dart';
import '../../utils/platform_detector.dart';
import '../../utils/dev_log_file.dart';
import '../../utils/formatters.dart';
import '../../widgets/corner_band.dart';
import '../../widgets/video_controls/old_school_controls.dart';
import 'old_school_controller.dart';

Widget _logo(OldSchoolController controller, OldSchoolChannel channel, double width, double dpr) {
  return Image(
    image: CachedNetworkImageProvider(
      controller.client.oldSchoolLogoUrl(channel, width: (width * dpr).round()),
      cacheManager: MediaImageCacheManager.instance,
    ),
    width: width,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) => SizedBox(width: width),
  );
}

/// The channel's logo, faint in the bottom-right corner of the full-screen
/// picture like a real channel's: about 35% opacity, about 6% of the
/// picture's width (about 230 px on 4K). With the controls up it grows a
/// little, shows in full and lifts above the button row, so it reads easily;
/// it settles back when they go (Adrian, 2026-10-15).
class OldSchoolWatermark extends StatelessWidget {
  final OldSchoolController controller;
  final OldSchoolChannel channel;
  final bool controlsVisible;

  const OldSchoolWatermark({super.key, required this.controller, required this.channel, this.controlsVisible = false});

  static const _change = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    if (channel.logoTag == null) return const SizedBox.shrink();
    final size = MediaQuery.sizeOf(context);
    final width = size.width * oldSchoolLogoWidth;
    final bottom = size.height * oldSchoolLogoBottom;
    final lift = math.max(0.0, oldSchoolLogoLiftedBottom - bottom);
    // Drawn at the grown size and scaled down when faint, so it stays sharp.
    return Positioned(
      right: size.width * oldSchoolLogoRight,
      bottom: bottom,
      child: IgnorePointer(
        child: AnimatedPadding(
          padding: EdgeInsets.only(bottom: controlsVisible ? lift : 0),
          duration: _change,
          curve: Curves.easeOut,
          child: AnimatedScale(
            scale: controlsVisible ? 1 : 1 / oldSchoolLogoGrow,
            alignment: Alignment.bottomRight,
            duration: _change,
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: controlsVisible ? 1 : 0.35,
              duration: _change,
              curve: Curves.easeOut,
              child: _logo(controller, channel, width * oldSchoolLogoGrow, MediaQuery.devicePixelRatioOf(context)),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Press Back again to leave", bottom centre.
class OldSchoolBackNote extends StatelessWidget {
  const OldSchoolBackNote({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned(
      left: 0,
      right: 0,
      bottom: MediaQuery.sizeOf(context).height * 0.06,
      child: IgnorePointer(
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(t.oldSchool.pressBackAgain, style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white)),
            ),
          ),
        ),
      ),
    );
  }
}

/// What covers the picture during a standby gap
/// (local/plans/old-school-standby-card.md): the filler picture from the
/// server's Standby library, full screen on black with nothing over it, or
/// the plain "Back soon" card when there is none or it won't load. Sized to
/// wherever the video is, full screen or the guide's corner window.
class OldSchoolStandbyCover extends StatelessWidget {
  final OldSchoolController controller;
  final OldSchoolEntry entry;
  final OldSchoolEntry? next;
  final bool showImage;
  final VoidCallback onImageFailed;

  const OldSchoolStandbyCover({
    super.key,
    required this.controller,
    required this.entry,
    required this.next,
    required this.showImage,
    required this.onImageFailed,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final card = _card(context, size);
          final id = entry.fillerItemId;
          if (!showImage || id == null) return card;
          final dpr = MediaQuery.devicePixelRatioOf(context);
          return Image(
            image: CachedNetworkImageProvider(
              controller.client.thumbnailUrl(
                '/Items/${Uri.encodeComponent(id)}/Images/Primary',
                width: (size.width * dpr).round(),
                height: (size.height * dpr).round(),
              ),
              cacheManager: MediaImageCacheManager.instance,
            ),
            width: size.width,
            height: size.height,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onImageFailed());
              return card;
            },
          );
        },
      ),
    );
  }

  /// "Back soon", "Programmes resume shortly" and what's next, scaled to the
  /// box so it reads in the corner window too.
  Widget _card(BuildContext context, Size size) {
    final scale = size.height / 1080;
    final is24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final upNext = next;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            t.oldSchool.backSoon,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 96 * scale, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 16 * scale),
          Text(
            t.oldSchool.resumeShortly,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 40 * scale),
          ),
          if (upNext != null && upNext.title.isNotEmpty) ...[
            SizedBox(height: 48 * scale),
            Text(
              '${t.oldSchool.upNext} · ${upNext.title} · '
              '${t.oldSchool.startsAt(time: formatClockTime(upNext.start.toLocal(), is24Hour: is24))}',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 32 * scale),
            ),
          ],
        ],
      ),
    );
  }
}

/// How long before a trailer's end its corner block fades out (Adrian,
/// 2026-10-16; the web does the same).
const oldSchoolPromoFadeOut = Duration(milliseconds: 400);

/// Whether [entry] is a break trailer that points at a film, show or course
/// (it has a promo).
bool oldSchoolIsPromo(OldSchoolEntry entry) => entry.kind == OldSchoolEntryKind.trailer && entry.promo != null;

/// Whether a break trailer's corner block shows with [left] of the open
/// trailer still to play, by the clock: from its first second until it
/// fades out at the end (Adrian, 2026-10-16: "on full time"). Unknown while
/// the file opens, which shows.
bool oldSchoolPromoShows(Duration? left) => left == null || left > oldSchoolPromoFadeOut;

/// Whether OK (or a click) on [entry]'s corner block opens its item: a film,
/// show or course you have. Coming soon is never pressable (PLAN_SHA_47
/// Amendment 4).
bool oldSchoolPromoOpens(OldSchoolEntry entry) => entry.promo != OldSchoolPromo.coming && entry.promoItemId != null;

/// The promo item's name: the film, show or course, never the trailer file.
String _promoTitle(OldSchoolEntry entry) =>
    entry.promoName ?? ((entry.seriesName?.isNotEmpty ?? false) ? entry.seriesName! : entry.name);

/// The header over [entry]'s trailer: its item's name and "Trailer · 2011 ·
/// PG-13" (the promo item's year and rating; the entry's own belong to the
/// trailer file), or "Trailer · coming soon".
OldSchoolTrailerTitle oldSchoolTrailerTitle(OldSchoolEntry entry) {
  final parts = <String>[t.oldSchool.trailer];
  if (entry.promo == OldSchoolPromo.coming) {
    parts.add(t.oldSchool.trailerComingSoon);
  } else {
    if (entry.promoYear != null) parts.add('${entry.promoYear}');
    if (entry.promoRating?.isNotEmpty ?? false) parts.add(entry.promoRating!);
  }
  return OldSchoolTrailerTitle(title: _promoTitle(entry), line: parts.join(' · '));
}

/// The header over a film's own trailer (local/plans/old-school-preroll-mouse.md):
/// the film's name and "Trailer · 2003 · PG-13", its own year and rating.
OldSchoolTrailerTitle oldSchoolPreRollTitle(OldSchoolEntry film) {
  final parts = <String>[t.oldSchool.trailer];
  if (film.year != null) parts.add('${film.year}');
  if (film.rating?.isNotEmpty ?? false) parts.add(film.rating!);
  final name = film.kind == OldSchoolEntryKind.episode && (film.seriesName?.isNotEmpty ?? false)
      ? film.seriesName!
      : film.name;
  return OldSchoolTrailerTitle(title: name, line: parts.join(' · '));
}

/// "2 h 7 min", or "47 min" under an hour.
String oldSchoolRunLength(Duration length) {
  final minutes = length.inMinutes % 60;
  return length.inHours == 0
      ? t.oldSchool.runMinutes(minutes: '$minutes')
      : t.oldSchool.runHoursMinutes(hours: '${length.inHours}', minutes: '$minutes');
}

Widget _poster(OldSchoolController controller, String itemId, String tag, double scale, double dpr) {
  if (DevLogFile.flag('noposter')) return const SizedBox.expand();
  return Image(
    image: CachedNetworkImageProvider(
      controller.client.thumbnailUrl(
        '/Items/${Uri.encodeComponent(itemId)}/Images/Primary?tag=${Uri.encodeQueryComponent(tag)}',
        width: (CornerLayout.posterWidth * scale * dpr).round(),
        height: (CornerLayout.posterHeight * scale * dpr).round(),
      ),
      cacheManager: MediaImageCacheManager.instance,
    ),
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
  );
}

/// The top-right block over a break trailer for a film, show or course
/// (PlezyFin PLAN_SHA_47): "Watch it now · Films › Real Steel · Also on … ·
/// Press OK to open it · Ends at 5:23 PM", with the item's poster. Shows for
/// the whole trailer whether the controls are up or not: it arrives step by
/// step once as the trailer starts (or on tuning into it) and fades out over
/// its last [oldSchoolPromoFadeOut]. OK (or a click) opens a film, show or
/// course you have; coming soon is not pressable.
///
/// It follows the open file, not the schedule's clock: a TV that paused
/// runs behind, and the next break's block showed over its film (PlezyFin
/// plan 88, 2026-10-27).
class OldSchoolPromoCorner extends StatefulWidget {
  final OldSchoolController controller;
  final ValueChanged<OldSchoolEntry>? onOpen;

  /// The break trailer that is the open file, or null.
  final OldSchoolEntry? Function() trailer;

  /// How much of the open trailer is left by the clock; null when unknown.
  final Duration? Function() trailerLeft;

  const OldSchoolPromoCorner({
    super.key,
    required this.controller,
    required this.trailer,
    required this.trailerLeft,
    this.onOpen,
  });

  @override
  State<OldSchoolPromoCorner> createState() => _OldSchoolPromoCornerState();
}

class _OldSchoolPromoCornerState extends State<OldSchoolPromoCorner> with SingleTickerProviderStateMixin {
  static const _steps = 20;
  late final AnimationController _entrance = AnimationController(vsync: this, duration: cornerUnit * _steps, value: 1);
  Timer? _tick;

  /// Fires at the fade-out point, which the half-second tick would miss.
  Timer? _fade;

  /// The trailer whose block shows, or showed last (kept while it fades out).
  OldSchoolEntry? _entry;
  bool _visible = false;
  int? _minute;

  @override
  void initState() {
    super.initState();
    _update(initial: true);
    // The open file decides when it shows; checked twice a second.
    _tick = Timer.periodic(const Duration(milliseconds: 500), (_) => _update());
  }

  @override
  void dispose() {
    _tick?.cancel();
    _fade?.cancel();
    _entrance.dispose();
    super.dispose();
  }

  void _update({bool initial = false}) {
    if (!mounted) return;
    final entry = widget.trailer();
    final left = entry == null ? null : widget.trailerLeft();
    final visible = entry != null && oldSchoolPromoShows(left);
    _fade?.cancel();
    if (visible && left != null) _fade = Timer(left - oldSchoolPromoFadeOut, _update);
    // "Ends at" counts from now, so it moves on with the clock.
    final minute = DateTime.now().minute;
    // A guide refresh brings new objects for the same trailer. A hidden
    // block keeps what it showed last, so fading out as the next trailer
    // starts never flashes that trailer's block (Adrian, 2026-10-14).
    final sameEntry = entry == null || !visible || (entry.start == _entry?.start && entry.itemId == _entry?.itemId);
    if (visible == _visible && sameEntry && minute == _minute) return;
    final arriving = visible && (!_visible || !sameEntry);
    void apply() {
      _visible = visible;
      if (visible) _entry = entry;
      _minute = minute;
    }

    if (initial) {
      apply();
    } else {
      setState(apply);
    }
    // Step by step, once per trailer; the controls coming and going don't
    // replay it.
    if (arriving) unawaited(_entrance.forward(from: 0));
  }

  @override
  Widget build(BuildContext context) {
    final entry = _entry;
    // Idle: an empty box that still fills its space. A 0x0 box as an
    // un-positioned child shrinks a loose Stack to nothing and clips its
    // siblings (the player page lost every control, 2026-10-14).
    if (entry == null || DevLogFile.flag('nocorner')) return const SizedBox.expand();
    final canOpen = _visible && oldSchoolPromoOpens(entry) && widget.onOpen != null;
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !canOpen,
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          // The fade out at the trailer's end; the entrance does its own
          // arriving.
          duration: oldSchoolPromoFadeOut,
          child: _block(context, entry, canOpen),
        ),
      ),
    );
  }

  Widget _block(BuildContext context, OldSchoolEntry entry, bool canOpen) {
    final size = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final s = size.width / 960;
    final is24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final title = _promoTitle(entry);
    final series = entry.promoItemType?.toLowerCase() == 'series';
    final date = entry.promoDate == null ? null : DateFormat('EEE d MMM').format(entry.promoDate!);
    final where = entry.promoLibrary == null
        ? title
        : t.oldSchool.promoWhere(library: entry.promoLibrary!, title: title);
    final (String headline, String? line) = switch (entry.promo!) {
      OldSchoolPromo.coming => (
        series ? t.oldSchool.promoNewSeries : t.oldSchool.promoComingSoon,
        date == null ? null : (series ? t.oldSchool.promoStarts(date: date) : t.oldSchool.promoArrives(date: date)),
      ),
      OldSchoolPromo.have => (series ? t.oldSchool.promoSeeShow : t.oldSchool.promoWatchNow, where),
      OldSchoolPromo.course => (t.oldSchool.promoWatchCourse, where),
    };
    final film = entry.promo == OldSchoolPromo.have && !series;
    final onAir = film ? entry.promoOnAir : null;
    final onAirLine = onAir == null
        ? null
        : t.oldSchool.promoAlsoOn(
            number: onAir.channelNumber,
            name: onAir.channelName,
            time:
                '${DateFormat('EEE').format(onAir.start.toLocal())} ${formatClockTime(onAir.start.toLocal(), is24Hour: is24)}',
          );
    // A film you have ends its full length from now, even if half-watched.
    final runTime = film ? entry.promoRunTime : null;
    final endsLine = runTime == null
        ? null
        : t.oldSchool.endsAt(time: formatClockTime(DateTime.now().add(runTime), is24Hour: is24));
    final opens = oldSchoolPromoOpens(entry);
    final hasPoster = entry.promoItemId != null && entry.promoImageTag != null;

    final a = _entrance;
    const n = _steps;
    final small = TextStyle(color: Colors.white70, fontSize: 14 * s, height: 1.25);
    final text = Padding(
      padding: EdgeInsets.fromLTRB(56 * s, 26 * s, 0, 10 * s),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .end,
        children: [
          cornerRiseStep(
            cornerStep(a, 4, 9, n, cornerSlideCurve),
            s,
            Column(
              mainAxisSize: .min,
              crossAxisAlignment: .end,
              children: [
                Text(
                  headline,
                  textAlign: .right,
                  style: TextStyle(color: cornerAmber, fontSize: 22 * s, fontWeight: .w800, height: 1.15),
                ),
                if (line != null)
                  Padding(
                    padding: EdgeInsets.only(top: 2 * s),
                    child: Text(
                      line,
                      textAlign: .right,
                      style: TextStyle(color: Colors.white, fontSize: 19 * s, fontWeight: .w700, height: 1.2),
                    ),
                  ),
              ],
            ),
          ),
          if (onAirLine != null)
            cornerFadeStep(
              cornerStep(a, 10, 14, n, Curves.ease),
              Padding(
                padding: EdgeInsets.only(top: 2 * s),
                child: Text(onAirLine, textAlign: .right, style: small),
              ),
            ),
          if (opens && PlatformDetector.isTV())
            cornerFadeStep(
              cornerStep(a, 13, 17, n, Curves.ease),
              Padding(
                padding: EdgeInsets.only(top: 6 * s),
                child: Text(t.oldSchool.promoOpenHint, textAlign: .right, style: small),
              ),
            ),
          if (endsLine != null)
            cornerFadeStep(
              cornerStep(a, 16, 20, n, Curves.ease),
              Padding(
                padding: EdgeInsets.only(top: 2 * s),
                child: Text(endsLine, textAlign: .right, style: small),
              ),
            ),
        ],
      ),
    );
    final layout = CustomMultiChildLayout(
      delegate: CornerLayout(onTop: true, scale: s, hasPoster: hasPoster),
      children: [
        LayoutId(
          id: CornerPart.band,
          child: cornerBandStep(cornerStep(a, 0, 5, n, cornerSlideCurve), const CornerBand(onTop: true)),
        ),
        LayoutId(id: CornerPart.text, child: text),
        if (hasPoster)
          LayoutId(
            id: CornerPart.poster,
            child: cornerSlideStep(
              cornerStep(a, 9, 14, n, cornerSlideCurve),
              (CornerLayout.posterWidth + 24 + 40) * s,
              _PulseGlow(
                active: canOpen,
                scale: s,
                child: _poster(widget.controller, entry.promoItemId!, entry.promoImageTag!, s, dpr),
              ),
            ),
          ),
      ],
    );
    return KeyedSubtree(
      key: ValueKey(entry.start),
      child: cornerTextBase(
        context,
        CornerClip(
          child: canOpen
              ? GestureDetector(
                  behavior: HitTestBehavior.deferToChild,
                  onTap: () => widget.onOpen!(entry),
                  child: layout,
                )
              : layout,
        ),
      ),
    );
  }
}

/// A slow amber glow pulsing round [child] while [active], so a poster
/// that OK (or a click) opens reads as pressable (Adrian, 2026-10-14).
class _PulseGlow extends StatefulWidget {
  final bool active;
  final double scale;
  final Widget child;

  const _PulseGlow({required this.active, required this.scale, required this.child});

  @override
  State<_PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<_PulseGlow> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_PulseGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _sync();
  }

  void _sync() {
    if (widget.active) {
      unawaited(_pulse.repeat(reverse: true));
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    final s = widget.scale;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_pulse.value);
        // The glow sits behind the poster, the edge on top of it.
        return DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: cornerAmber.withValues(alpha: 0.25 + 0.45 * t),
                blurRadius: (10 + 14 * t) * s,
                spreadRadius: (1 + 3 * t) * s,
              ),
            ],
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(
                color: cornerAmber.withValues(alpha: 0.55 + 0.45 * t),
                width: 2.5 * s,
              ),
            ),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Over a film's own trailer (PlezyFin PLAN_SHA_46/47): a band on the
/// bottom-right edge with "Up next", the film's name (wrapping, in full),
/// "2003 · PG-13 · 3 h 21 min · Ends at 6:34 PM" and an amber "Starts in
/// 1:22" counting down to the film, its poster breaking out above, and the
/// channel's logo in the top-right corner instead of the watermark. Shows
/// for the whole trailer and arrives step by step (PLAN_SHA_47 Amendment
/// 6); it fades while the player's controls are up ([hidden]), which carry
/// the film's name and one timeline over trailer and film.
class OldSchoolPreRollCard extends StatefulWidget {
  final OldSchoolController controller;
  final OldSchoolChannel channel;

  /// The film whose trailer is playing, or the programme starting; null
  /// hides the card.
  final OldSchoolEntry? film;

  /// How much of the trailer is left; null when unknown. Without it the
  /// card is "Now playing" for a programme starting, with no countdown
  /// (local/plans/old-school-episode-banner.md).
  final Duration? Function()? trailerLeft;

  /// Faded out without leaving: the player's controls are up over its
  /// corner. It comes back as it was, without its entrance again.
  final bool hidden;

  const OldSchoolPreRollCard({
    super.key,
    required this.controller,
    required this.channel,
    required this.film,
    this.trailerLeft,
    this.hidden = false,
  });

  @override
  State<OldSchoolPreRollCard> createState() => _OldSchoolPreRollCardState();
}

class _OldSchoolPreRollCardState extends State<OldSchoolPreRollCard> with SingleTickerProviderStateMixin {
  static const _steps = 17;
  late final AnimationController _entrance = AnimationController(vsync: this, duration: cornerUnit * _steps);
  Timer? _tick;

  /// The film shown, or shown last (kept while the card fades out).
  OldSchoolEntry? _film;

  @override
  void initState() {
    super.initState();
    _film = widget.film;
    if (_film != null) unawaited(_entrance.forward(from: 0));
    // The countdown ticks every second.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.film != null) setState(() {});
    });
  }

  @override
  void didUpdateWidget(OldSchoolPreRollCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final film = widget.film;
    if (film == null || identical(film, _film)) return;
    final arriving = oldWidget.film == null || film.start != _film?.start || film.itemId != _film?.itemId;
    _film = film;
    if (arriving) unawaited(_entrance.forward(from: 0));
  }

  @override
  void dispose() {
    _tick?.cancel();
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final film = _film;
    // Idle: fills its space, never a 0x0 box (see OldSchoolPromoCorner).
    if (film == null || DevLogFile.flag('nopreroll')) return const SizedBox.expand();
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: widget.film == null || widget.hidden ? 0 : 1,
          duration: const Duration(milliseconds: 350),
          child: _card(context, film),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, OldSchoolEntry film) {
    final size = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final s = size.width / 960;
    final is24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final upNext = widget.trailerLeft != null;
    final left = widget.trailerLeft?.call() ?? Duration.zero;
    final leftSeconds = left.isNegative ? 0 : (left.inMilliseconds / 1000).round();
    final countdown = '${leftSeconds ~/ 60}:${(leftSeconds % 60).toString().padLeft(2, '0')}';
    final runTime = film.runTime;
    // The film starts when its trailer ends, and may play a little slowed.
    final wallRunTime = film.wallRunTime;
    final ends = wallRunTime == null ? null : DateTime.now().add(Duration(seconds: leftSeconds)).add(wallRunTime);
    final episodeLine = film.special
        ? t.oldSchool.specialPresentation
        : (film.kind == OldSchoolEntryKind.episode ? film.subtitle : '');
    final details = [
      if (film.year != null) '${film.year}',
      if (film.rating?.isNotEmpty ?? false) film.rating!,
      if (runTime != null) oldSchoolRunLength(runTime),
      if (ends != null) t.oldSchool.endsAt(time: formatClockTime(ends, is24Hour: is24)),
    ].join(' · ');
    final poster = film.poster;

    final a = _entrance;
    const n = _steps;
    final headline = TextStyle(color: cornerAmber, fontSize: 22 * s, fontWeight: .w800, height: 1.15);
    final text = Padding(
      // The band's top edge sits a fixed 7 above "Up next", so a long name
      // makes it taller with the same gap.
      padding: EdgeInsets.fromLTRB(56 * s, 7 * s, 0, 16 * s),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .end,
        children: [
          cornerRiseStep(
            cornerStep(a, 4, 9, n, cornerSlideCurve),
            s,
            Column(
              mainAxisSize: .min,
              crossAxisAlignment: .end,
              children: [
                Text(upNext ? t.oldSchool.upNext : t.oldSchool.nowPlaying, textAlign: .right, style: headline),
                Padding(
                  padding: EdgeInsets.only(top: 2 * s),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 300 * s),
                    child: Text(
                      film.title,
                      textAlign: .right,
                      style: TextStyle(color: Colors.white, fontSize: 19 * s, fontWeight: .w700, height: 1.2),
                    ),
                  ),
                ),
                if (episodeLine.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 2 * s),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 300 * s),
                      child: Text(
                        episodeLine,
                        textAlign: .right,
                        style: TextStyle(color: Colors.white, fontSize: 16 * s, fontWeight: .w600, height: 1.2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (details.isNotEmpty)
            cornerFadeStep(
              cornerStep(a, 10, 14, n, Curves.ease),
              Padding(
                padding: EdgeInsets.only(top: 6 * s),
                child: Text(
                  details,
                  textAlign: .right,
                  style: TextStyle(color: Colors.white70, fontSize: 14 * s, height: 1.25),
                ),
              ),
            ),
          if (upNext)
            cornerFadeStep(
              cornerStep(a, 13, 17, n, Curves.ease),
              Padding(
                padding: EdgeInsets.only(top: 6 * s),
                child: Text(
                  t.oldSchool.startsIn(time: countdown),
                  textAlign: .right,
                  style: headline.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
            ),
        ],
      ),
    );
    final logoHeight = 54 * s;
    return cornerTextBase(
      context,
      CornerClip(
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomMultiChildLayout(
                delegate: CornerLayout(onTop: false, scale: s, hasPoster: poster != null),
                children: [
                  LayoutId(
                    id: CornerPart.band,
                    child: cornerBandStep(cornerStep(a, 0, 5, n, cornerSlideCurve), const CornerBand(onTop: false)),
                  ),
                  LayoutId(id: CornerPart.text, child: text),
                  if (poster != null)
                    LayoutId(
                      id: CornerPart.poster,
                      child: cornerSlideStep(
                        cornerStep(a, 9, 14, n, cornerSlideCurve),
                        (CornerLayout.posterWidth + 24 + 40) * s,
                        _poster(widget.controller, poster.itemId, poster.tag, s, dpr),
                      ),
                    ),
                ],
              ),
            ),
            // The channel's logo, top right, at full strength; it stands in for
            // the watermark, which the band covers. Fades in with the band.
            if (widget.channel.logoTag != null)
              Positioned(
                top: size.height * 0.04,
                right: size.width * 0.025,
                height: logoHeight,
                child: cornerFadeStep(
                  cornerStep(a, 0, 5, n, Curves.ease),
                  Image(
                    image: CachedNetworkImageProvider(
                      widget.controller.client.oldSchoolLogoUrl(widget.channel, width: (logoHeight * 2 * dpr).round()),
                      cacheManager: MediaImageCacheManager.instance,
                    ),
                    height: logoHeight,
                    fit: BoxFit.contain,
                    alignment: Alignment.topRight,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
