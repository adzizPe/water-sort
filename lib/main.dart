import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'art.dart';
import 'android_ads.dart';
import 'hints.dart';
import 'ad_slots.dart';
import 'design.dart';
import 'game.dart';
import 'levels.dart';
import 'progress.dart';
import 'dialogs.dart';
import 'daily.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferences.getInstance();
  // Decode the first illustration before Flutter replaces the native launch window.
  final ready = Completer<void>();
  final stream = AssetImage(Sheet.cover.path).resolve(ImageConfiguration.empty);
  final listener = ImageStreamListener((info, _) {
    info.dispose();
    if (!ready.isCompleted) ready.complete();
  }, onError: (Object e, StackTrace? trace) {
    if (!ready.isCompleted) ready.complete();
  });
  stream.addListener(listener);
  await ready.future;
  stream.removeListener(listener);
  final ads = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? AndroidAds()
      : null;
  runApp(WaterSort(await prefs, adProvider: ads, reminders: true));
}

enum Screen { splash, menu, levels, play, victory, timeout }

class WaterSort extends StatelessWidget {
  const WaterSort(this.prefs,
      {this.adProvider, this.reminders = false, super.key});
  final bool reminders;
  final AdProvider? adProvider;
  final SharedPreferences prefs;
  @override
  Widget build(BuildContext context) => MaterialApp(
      title: 'Water Sort',
      builder: reminders ? (_, child) => DailyGate(prefs, child!) : null,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: Home(prefs, adProvider: adProvider));
}

class Home extends StatefulWidget {
  const Home(this.prefs, {this.adProvider, super.key});
  final AdProvider? adProvider;
  final SharedPreferences prefs;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with TickerProviderStateMixin {
  late final Progress progress;
  late final hints = HintQuota(widget.prefs);
  late final ads = AdSlots(widget.prefs, provider: widget.adProvider);
  Puzzle game = Puzzle();
  late final AnimationController pour, raise, burst;
  int? celebrating;
  late final Timer timer;
  Screen screen = Screen.splash;
  int? selected, destination;
  Move? move;
  int? queuedSource;
  String? notice;
  bool solving = false;
  int earned = 0;
  int chapter = 0;
  static const perPage = 30;
  Timer? countdown;
  final seconds = ValueNotifier<int>(0);
  String get clockKey => 'seconds${game.level}';
  void saveClock() {
    if (timeLimit(game.level) > 0 && !game.won) {
      widget.prefs.setInt(clockKey, seconds.value);
    }
  }

  void startClock({bool fresh = false}) {
    countdown?.cancel();
    final limit = timeLimit(game.level);
    if (limit == 0) return;
    seconds.value = fresh
        ? limit
        : (widget.prefs.getInt(clockKey) ?? limit).clamp(1, limit);
    if (fresh) saveClock();
    countdown = Timer.periodic(const Duration(seconds: 1), (tick) {
      if (screen != Screen.play || game.won) {
        tick.cancel();
        return;
      }
      if (solving ||
          ModalRoute.of(context)?.isCurrent != true ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      if (seconds.value > 0) seconds.value--;
      if (seconds.value == 0) {
        if (move != null) {
          pour.stop();
          move = null;
          queuedSource = null;
        }
        tick.cancel();
        game.reset();
        widget.prefs.remove(clockKey);
        unawaited(progress.save(game));
        go(Screen.timeout);
      } else if (seconds.value % 5 == 0) {
        saveClock();
      }
    });
  }

  Widget expired() => FoamPanel(
      name: 'GAME OVER',
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.hourglass_disabled_rounded,
            color: Colors.deepOrange, size: 48),
        Text('Waktu Level ${game.level} habis',
            style: const TextStyle(
                fontSize: 19, color: navy, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        GameButton('Coba lagi', Icons.refresh, () => open(game.level),
            lime: true),
        const SizedBox(height: 10),
        GameButton(
            'Pilih level', Icons.grid_view_rounded, () => go(Screen.levels))
      ]));

  bool get busy =>
      move != null || solving || (screen == Screen.play && game.won);

  @override
  void initState() {
    super.initState();
    progress = Progress(widget.prefs);
    audio.invokeMethod<void>('playing', false);
    audio.invokeMethod<void>('effects', progress.effects);
    audio.invokeMethod<void>('music', false);
    pour = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 550));
    burst = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 680));
    raise = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 80));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        precacheImage(AssetImage(Sheet.menu.path), context);
        precacheImage(AssetImage(Sheet.play.path), context);
      }
    });
    timer = Timer(const Duration(milliseconds: 1950), () => go(Screen.menu));
  }

  @override
  void dispose() {
    countdown?.cancel();
    seconds.dispose();
    timer.cancel();
    pour.dispose();
    raise.dispose();
    burst.dispose();
    super.dispose();
  }

  void clear() {
    selected = null;
    destination = null;
    notice = null;
  }

  void cancelBurst() {
    burst.stop();
    celebrating = null;
  }

  void go(Screen next) {
    if (busy) return;
    if (screen == Screen.play && next != Screen.play) {
      countdown?.cancel();
      if (next != Screen.timeout) saveClock();
    }
    if (next == Screen.levels) {
      chapter =
          ((screen == Screen.menu ? progress.unlocked : game.level) - 1) ~/
              perPage;
    }
    if (screen == Screen.splash && next == Screen.menu) {
      final provider = ads.provider;
      if (provider is AndroidAds) unawaited(provider.request('start'));
      audio.invokeMethod<void>('music', progress.music);
    }
    audio.invokeMethod<void>('playing', next == Screen.play);
    setState(() {
      clear();
      cancelBurst();
      screen = next;
    });
  }

  void open(int level) {
    if (busy || level > progress.unlocked) return;
    game = progress.open(level);
    go(Screen.play);
    startClock();
  }

  void select(int i) {
    selected = i;
    raise.forward(from: .2);
  }

  Future<void> hint() async {
    if (busy) return;
    final extra = hints.left == 0;
    bool payWithCoins = false;
    if (extra) {
      final watch = await hintOffer(context, hints, progress.coins);
      payWithCoins = watch == false;
      if (!mounted || watch == null || screen != Screen.play || busy) return;
    }
    setState(() {
      clear();
      solving = true;
    });
    final step = game.board.length <= 4
        ? Puzzle.hint(game.board)
        : await compute(Puzzle.hint, game.board);
    if (!mounted) return;
    if (step != null && extra && hints.left == 0) {
      bool awarded = false;
      try {
        awarded = payWithCoins
            ? await progress.buyHint()
            : await ads.provider?.earnHint() ?? false;
      } catch (_) {
        awarded = false;
      }
      if (!mounted) return;
      if (!awarded) {
        setState(() {
          solving = false;
          notice = payWithCoins
              ? 'Pembelian Hint gagal.'
              : ads.provider is AndroidAds
                  ? (ads.provider as AndroidAds).message
                  : 'Iklan belum tersedia.';
        });
        return;
      }
    } else if (step != null) {
      unawaited(hints.spend());
    }
    if (!mounted) return;
    setState(() {
      solving = false;
      if (step == null) {
        notice = 'Hint belum ditemukan. Coba Undo atau Reset.';
      } else {
        select(step.from);
        destination = step.to;
        notice = '${step.from + 1} → ${step.to + 1}';
      }
    });
  }

  Future<void> tap(int i) async {
    // Accept one next selection during the return, never an automatic pour.
    if (move != null && pour.value >= .75) {
      queuedSource = i;
      return;
    }
    if (busy || screen != Screen.play) return;
    if (progress.effects) audio.invokeMethod<void>('tap');
    final from = selected;
    if (from == null || from == i) {
      setState(() {
        clear();
        if (game.board[i].isEmpty) {
          notice = 'Pilih tabung berisi air.';
        } else if (from == null) {
          select(i);
        }
      });
      return;
    }
    final count = Puzzle.amount(game.board, from, i);
    if (count == 0) {
      setState(() => notice = 'Tabung tujuan penuh.');
      return;
    }
    setState(() {
      clear();
      raise.stop();
      move = (from: from, to: i, count: count);
    });
    if (progress.effects) {
      Future.delayed(const Duration(milliseconds: 110), () {
        if (mounted && move != null && progress.effects) {
          audio.invokeMethod<void>('pour');
        }
      });
    }
    try {
      await pour.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    final wasComplete = Puzzle.complete(game.board[i]);
    setState(() {
      game.pour(from, i);
      move = null;
      final next = queuedSource;
      queuedSource = null;
      if (!game.won && next != null && game.board[next].isNotEmpty) {
        select(next);
      }
      if (!wasComplete && Puzzle.complete(game.board[i])) celebrating = i;
      if (game.won) {
        countdown?.cancel();
        final best = progress.best(game.level);
        earned =
            prize(game.level, max(best, game.stars)) - prize(game.level, best);
      }
    });
    // Save the committed move immediately, including the last winning pour.
    saveClock();
    final saving = progress.save(game);
    if (celebrating == i) {
      if (progress.effects && !game.won) audio.invokeMethod<void>('complete');
      burst.duration = Duration(milliseconds: game.won ? 180 : 680);
      try {
        await burst.forward(from: 0).orCancel;
      } on TickerCanceled {
        await saving;
        return;
      }
      if (!mounted) return;
      setState(() {
        celebrating = null;
        if (game.won) {
          screen = Screen.victory;
          unawaited(ads.afterWin());
          if (progress.effects) audio.invokeMethod<void>('win');
        }
      });
    }
    await saving;
  }

  Future<void> reset() async {
    if (!await confirm(context, 'Ulangi Level ${game.level}?',
            'Riwayat Undo akan dihapus.') ||
        !mounted) return;
    setState(() {
      clear();
      cancelBurst();
      game.reset();
    });
    startClock(fresh: true);
    await progress.save(game);
  }

  void undo() {
    setState(() {
      clear();
      cancelBurst();
      game.undo();
    });
    progress.save(game);
  }

  Widget title(String text, [double size = 28]) =>
      outlined(text, size, stroke: size / 13);
  Widget stars(int n, {double size = 40}) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        for (int i = 0; i < 3; i++)
          Icon(i < n ? Icons.star_rounded : Icons.star_outline_rounded,
              size: i == 1 ? size * 1.18 : size,
              color: i < n ? Colors.amberAccent : const Color(0xff72dfff),
              shadows: const [
                Shadow(color: ink, offset: Offset(0, 2), blurRadius: 3)
              ])
      ]);

  Widget round(String label, Widget pic, VoidCallback tap) => SizedBox.square(
      dimension: 50,
      child: PictureButton(label, pic, busy ? null : tap, pad: 4));

  Widget cover(double h) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: h),
      child: RepaintBoundary(
          child: feather(const Slice(Sheet.cover, 0, 0, 941, 1329),
              sides: .115, top: .12, bottom: .035)));

  Widget menu(double h) {
    final resume = progress.saved(progress.last).isNotEmpty;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      wallet(progress),
      const SizedBox(height: 6),
      cover(
          max(240, h - (resume ? 236 : 162) - (ads.provider == null ? 0 : 70))),
      const SizedBox(height: 4),
      SizedBox(
          width: 210,
          child: PictureButton('Mulai', playButton, () => go(Screen.levels))),
      if (resume) ...[
        const SizedBox(height: 8),
        SizedBox(
            width: 228,
            child: GameButton('Lanjutkan • ${progress.last}', Icons.play_circle,
                () => open(progress.last)))
      ],
      const SizedBox(height: 12),
      if (ads.provider != null) ads.provider!.menuBanner()
    ]);
  }

  double dragDistance = 0;
  int direction = 1;
  void turnPage(int delta) {
    setState(() {
      direction = delta;
      chapter = (chapter + delta) % ((levels.length + perPage - 1) ~/ perPage);
    });
  }

  Widget pageArrow(int delta) => Semantics(
      label: delta < 0 ? 'Halaman sebelumnya' : 'Halaman berikutnya',
      button: true,
      child: Press(
          child: Shine(
              radius: 25,
              child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                      borderRadius: BorderRadius.circular(25),
                      onTap: () => turnPage(delta),
                      child: SizedBox(
                          width: 58,
                          height: 48,
                          child: Icon(
                              delta < 0
                                  ? Icons.chevron_left_rounded
                                  : Icons.chevron_right_rounded,
                              size: 40,
                              color: Colors.white,
                              shadows: const [
                                Shadow(color: navy, offset: Offset(0, 2))
                              ])))))));

  Widget levelsPage(double h) {
    final width = MediaQuery.sizeOf(context).width;
    final cols = width < 300 ? 4 : 5;
    final first = chapter * perPage + 1;
    final last = min(first + perPage - 1, levels.length);
    final rows = (perPage / cols).ceil();
    final logoHeight = (h * .21).clamp(98.0, 190.0);
    final tileHeight =
        ((h - 128 - logoHeight - (rows - 1) * 7) / rows).clamp(48.0, 78.0);
    final unlocked = progress.unlocked;
    return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => dragDistance = 0,
        onHorizontalDragUpdate: (event) => dragDistance += event.delta.dx,
        onHorizontalDragEnd: (event) {
          final speed = event.primaryVelocity ?? 0;
          if (dragDistance.abs() < 40 && speed.abs() < 450) return;
          turnPage((speed.abs() >= 450 ? speed : dragDistance) < 0 ? 1 : -1);
        },
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
              height: logoHeight,
              child: Stack(alignment: Alignment.topCenter, children: [
                menuLogo(),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      round('Kembali', back, () => go(Screen.menu)),
                      round('Pengaturan', gearRound,
                          () => settings(context, progress, ads.provider))
                    ])
              ])),
          Row(children: [
            pageArrow(-1),
            Expanded(
                child: Center(
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: title('Level $first - $last', 20)))),
            pageArrow(1)
          ]),
          const SizedBox(height: 10),
          ClipRect(
              child: TweenAnimationBuilder<double>(
                  key: ValueKey(chapter),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  tween: Tween(begin: direction * .28, end: 0),
                  builder: (_, x, child) => FractionalTranslation(
                      translation: Offset(x, 0), child: child),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: GridView(
                          padding: EdgeInsets.symmetric(
                              horizontal: width >= 340 ? 8 : 2),
                          shrinkWrap: true,
                          clipBehavior: Clip.none,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  mainAxisSpacing: 7,
                                  crossAxisSpacing: 7,
                                  mainAxisExtent: tileHeight),
                          children: [
                            for (int i = first; i <= last; i++)
                              levelTile(i, unlocked)
                          ]))))
        ]));
  }

  Widget levelTile(int level, int unlocked) {
    final locked = level > unlocked, score = progress.best(level);
    final active = level == unlocked;
    final gift = level == 30 || timeLimit(level) > 0;
    return Semantics(
        label: 'Level $level${locked ? ", terkunci" : ""}',
        button: true,
        enabled: !locked,
        child: Press(
            enabled: !locked,
            child: Shine(
                radius: 15,
                colors: active ? leaf : ocean,
                glow: active || gift,
                child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: locked ? null : () => open(level),
                        child: Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              Padding(
                                  padding: EdgeInsets.fromLTRB(
                                      4, score > 0 ? 9 : 4, 4, 2),
                                  child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: outlined('$level', 26,
                                          edge: active
                                              ? const Color(0xff086315)
                                              : navy,
                                          stroke: 2))),
                              if (locked)
                                const Positioned(
                                    right: -3,
                                    top: -3,
                                    child: DecoratedBox(
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: navy),
                                        child: Padding(
                                            padding: EdgeInsets.all(2),
                                            child: Icon(Icons.lock_rounded,
                                                color: Colors.white,
                                                size: 11)))),
                              if (score > 0)
                                Positioned(
                                    top: -7,
                                    right: gift ? 0 : null,
                                    child: stars(score, size: gift ? 10 : 15)),
                              if (gift)
                                const Positioned(
                                    left: -5,
                                    top: -5,
                                    width: 23,
                                    height: 23,
                                    child: LevelGift()),
                              if (progress.saved(level).isNotEmpty)
                                const Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Icon(Icons.play_arrow, size: 16))
                            ]))))));
  }

  Widget playBar() =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        round('Kembali', back, () => go(Screen.levels)),
        Expanded(
            child: Center(
                child: SizedBox(
                    width: 168,
                    height: 67,
                    child: Stack(alignment: Alignment.topCenter, children: [
                      SizedBox(
                          width: 166,
                          height: 50,
                          child: Shine(
                              radius: 25,
                              child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(10, 3, 10, 13),
                                  child: FittedBox(
                                      child:
                                          title('Level ${game.level}', 24))))),
                      Positioned(
                          bottom: 0,
                          child: stars(progress.best(game.level), size: 27))
                    ])))),
        round('Pengaturan', gearRound,
            () => settings(context, progress, ads.provider))
      ]);

  Widget board() {
    final layout = Layout(game.board.length, game.level);
    return SizedBox(
        width: 360,
        height: layout.height,
        child: Stack(children: [
          for (final background in const [true, false])
            Positioned.fill(
                child: RepaintBoundary(
                    child: CustomPaint(
                        painter: GlassPainter(game.board, selected, move, pour,
                            raise, destination,
                            level: game.level, background: background)))),
          if (celebrating != null)
            Positioned.fill(
                child: IgnorePointer(
                    child: RepaintBoundary(
                        child: CustomPaint(
                            key: ValueKey('burst$celebrating'),
                            painter: TubeBurst(layout.point(celebrating!),
                                layout.scale, burst))))),
          for (int i = 0; i < game.board.length; i++)
            Positioned(
                left: layout.point(i).dx - layout.hitWidth / 2,
                top: layout.point(i).dy - 4 - (selected == i ? 20 : 0),
                width: layout.hitWidth,
                height: (layout.flask
                        ? 126 * layout.scale + 20
                        : 174 * layout.scale + 34) +
                    (selected == i ? 20 : 0),
                child: Semantics(
                    button: true,
                    selected: selected == i,
                    label:
                        'Tabung ${i + 1}, ${game.board[i].isEmpty ? "kosong" : game.board[i].map((e) => e.name).join(", ")}',
                    child: GestureDetector(
                        key: ValueKey('tube$i'),
                        behavior: HitTestBehavior.opaque,
                        onTap: solving || game.won ? null : () => tap(i),
                        child: Align(
                            alignment: Alignment.bottomCenter,
                            child: destination != null &&
                                    (destination == i || selected == i)
                                ? title('${i + 1}', 16)
                                : null))))
        ]));
  }

  Widget play(double h) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      playBar(),
      if (game.level > 30)
        SizedBox(
            height: 36,
            child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Shine(
                    colors: timeLimit(game.level) > 0 ? sunset : ocean,
                    child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          if (timeLimit(game.level) > 0) ...[
                            const Icon(Icons.timer, color: Colors.white),
                            ValueListenableBuilder<int>(
                                valueListenable: seconds,
                                builder: (_, s, child) => title(
                                    '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}  ',
                                    18))
                          ] else if (levels[game.level - 1]
                                  .tubes
                                  .endsWith('||') ==
                              false)
                            title('1 ruang  ', 15),
                          const SizedBox.square(dimension: 21, child: coin),
                          title(
                              progress.best(game.level) == 0
                                  ? ' +${levels[game.level - 1].reward}  '
                                  : '  ',
                              16),
                          const Icon(Icons.star_rounded, color: Colors.amber),
                          title(
                              progress.best(game.level) == 3
                                  ? ' Sempurna'
                                  : ' x3 +10',
                              16)
                        ]))))),
      SizedBox(
          height: 32,
          child: Center(
              child: solving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : notice != null
                      ? FittedBox(
                          fit: BoxFit.scaleDown, child: title(notice!, 16))
                      : Tooltip(
                          message:
                              '${game.steps} langkah • Target ${game.target}',
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.swap_horiz_rounded,
                                size: 19, color: Colors.cyanAccent),
                            const SizedBox(width: 4),
                            title('${game.steps} / ${game.target}', 15)
                          ])))),
      SizedBox(
          height: max(
              275,
              min(h - (game.level > 30 ? 257 : 221),
                  Layout(game.board.length, game.level).height * 1.23)),
          width: double.infinity,
          child: FittedBox(child: board())),
      Row(children: [
        Expanded(
            child: PictureButton(
                'Undo', undoButton, busy || game.steps == 0 ? null : undo)),
        const SizedBox(width: 10),
        Expanded(
            child: PictureButton('Reset', resetButton, busy ? null : reset)),
        const SizedBox(width: 10),
        Expanded(
            child: PictureButton(
                'Hint',
                AspectRatio(
                    aspectRatio: 1.53,
                    child: Shine(
                        colors: sunset,
                        radius: 21,
                        child: FittedBox(
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                              const SizedBox.square(
                                  dimension: 34, child: hintBulb),
                              HintLabel(hints),
                              const SizedBox(height: 4)
                            ])))),
                busy ? null : hint))
      ])
    ]);
  }

  Widget victory() => TweenAnimationBuilder<double>(
      tween: Tween(begin: .88, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      builder: (_, value, child) => Transform.scale(scale: value, child: child),
      child: RepaintBoundary(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        FoamPanel(
            name: 'LEVEL COMPLETED',
            content: Column(children: [
              stars(game.stars, size: 50),
              Text('Level ${game.level} • ${game.steps} langkah',
                  style: const TextStyle(
                      color: navy, fontSize: 18, fontWeight: FontWeight.w900)),
              if (earned > 0) ...[
                const SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const SizedBox.square(dimension: 28, child: coin),
                  const SizedBox(width: 7),
                  outlined('+$earned Coin', 21,
                      color: const Color(0xffffdf46),
                      edge: const Color(0xff843b00))
                ])
              ]
            ])),
        const SizedBox(height: 18),
        if (game.level < levels.length)
          GameButton('Lanjutkan', Icons.play_arrow, () => open(game.level + 1),
              lime: true)
        else
          title('Semua level selesai!', 20),
        const SizedBox(height: 14),
        GameButton(
            'Pilih level', Icons.grid_view_rounded, () => go(Screen.levels)),
        const SizedBox(height: 14),
        GameButton('Main lagi', Icons.refresh, () {
          game.reset();
          open(game.level);
          progress.save(game);
        })
      ])));

  @override
  Widget build(BuildContext context) {
    final root = screen == Screen.menu || screen == Screen.splash;
    return PopScope(
        canPop: root,
        onPopInvokedWithResult: (popped, result) {
          if (!popped && !root) {
            go(screen == Screen.levels ? Screen.menu : Screen.levels);
          }
        },
        child: Scaffold(
            body: Container(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: screen == Screen.play
                            ? const [
                                Color(0xff04189a),
                                Color(0xff191ec2),
                                Color(0xff4214c8),
                                Color(0xff9310c7),
                                Color(0xff7411d8)
                              ]
                            : screen == Screen.levels
                                ? const [
                                    Color(0xff0511ae),
                                    Color(0xff0e22df),
                                    Color(0xff3d12d3),
                                    Color(0xff9110d6),
                                    Color(0xff0c1af4)
                                  ]
                                : const [
                                    Color(0xff061592),
                                    Color(0xff1914bb),
                                    Color(0xff5411c9),
                                    Color(0xff930ad5),
                                    Color(0xff3205ed)
                                  ])),
                child: Stack(fit: StackFit.expand, children: [
                  RepaintBoundary(
                      child: CustomPaint(
                          painter: Sky(screen == Screen.play ||
                              screen == Screen.victory))),
                  if (screen != Screen.play)
                    const Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(child: Wave())),
                  SafeArea(child: LayoutBuilder(builder: (context, box) {
                    final h = box.maxHeight;
                    final page = switch (screen) {
                      Screen.splash =>
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          cover(max(230, h - 90)),
                          const SizedBox(height: 12),
                          const SizedBox(
                              width: 160,
                              child: LinearProgressIndicator(
                                  semanticsLabel: 'Water Sort',
                                  color: Colors.cyanAccent))
                        ]),
                      Screen.menu => menu(h),
                      Screen.levels => levelsPage(h),
                      Screen.play => play(h),
                      Screen.timeout => expired(),
                      Screen.victory => victory()
                    };
                    return SingleChildScrollView(
                        key: ValueKey(screen),
                        child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: h),
                            child: Center(
                                child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        12, 8, 12, 35),
                                    child: SizedBox(
                                        width: min(450, box.maxWidth - 24),
                                        child: page)))));
                  }))
                ]))));
  }
}
