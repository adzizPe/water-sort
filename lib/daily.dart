import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'art.dart';
import 'dialogs.dart';
import 'design.dart';
import 'progress.dart';

class DailyGate extends StatefulWidget {
  const DailyGate(this.prefs, this.child, {super.key});
  final SharedPreferences prefs;
  final Widget child;
  @override
  State<DailyGate> createState() => _DailyGateState();
}

class _DailyGateState extends State<DailyGate> with WidgetsBindingObserver {
  static const play = OptionalMethodChannel('water/updates');
  late final progress = Progress(widget.prefs);
  late final Timer start;
  bool update = false, daily = false, error = false;
  int sequence = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    start = Timer(const Duration(seconds: 2), () => refresh(first: true));
  }

  @override
  void dispose() {
    start.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !start.isActive) refresh();
  }

  Future<bool?> request(String method) async {
    try {
      return await play
          .invokeMethod<bool>(method)
          .timeout(const Duration(seconds: 8));
    } on PlatformException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  Future<void> refresh({bool first = false}) async {
    final id = ++sequence;
    final check = request('check');
    final before = progress.attendance;
    final added = await progress.checkIn(DateTime.now());
    if (!mounted) return;
    if (added || (first && before < 14)) setState(() => daily = true);
    final required = await check;
    if (mounted && id == sequence && required != null) {
      setState(() => update = required);
    }
  }

  Future<void> open() async {
    final ok = await request('open');
    if (mounted) setState(() => error = ok != true);
  }

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        ExcludeSemantics(
            excluding: update || daily,
            child:
                ExcludeFocus(excluding: update || daily, child: widget.child)),
        if (update || daily) ...[
          const ModalBarrier(dismissible: false, color: Color(0x99000948)),
          Material(
              type: MaterialType.transparency,
              child: SafeArea(
                  child: Center(
                      child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 400),
                              child: DefaultTextStyle(
                                  style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      color: navy,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                  child: update
                                      ? FoamPanel(
                                          name: 'Update wajib',
                                          content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                    Icons.system_update_rounded,
                                                    size: 52,
                                                    color: Colors.blue),
                                                const Text(
                                                    'Versi baru Water Sort tersedia. Perbarui game untuk melanjutkan.',
                                                    textAlign:
                                                        TextAlign.center),
                                                if (error)
                                                  const Text(
                                                      'Buka Water Sort di Google Play secara manual.'),
                                                const SizedBox(height: 16),
                                                GameButton(
                                                    'Update sekarang',
                                                    Icons.download_rounded,
                                                    open,
                                                    lime: true),
                                                const SizedBox(height: 10),
                                                GameButton(
                                                    'Cek ulang',
                                                    Icons.refresh,
                                                    () => refresh())
                                              ]))
                                      : AttendanceCard(
                                          progress.attendance,
                                          () => setState(
                                              () => daily = false))))))))
        ]
      ]);
}

class AttendanceCard extends StatelessWidget {
  const AttendanceCard(this.days, this.close, {super.key});
  final int days;
  final VoidCallback close;
  @override
  Widget build(BuildContext context) => FoamPanel(
      name: 'Absensi Harian',
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Hari ke-$days dari 14',
            style: const TextStyle(
                fontSize: 19, color: navy, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        for (final start in [1, 8])
          Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                for (int i = start; i < start + 7; i++)
                  Expanded(
                      child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1.5),
                          child: Shine(
                              radius: 10,
                              colors: i <= days
                                  ? leaf
                                  : i == 14
                                      ? sunset
                                      : ocean,
                              glow: i == days,
                              child: SizedBox(
                                  height: 54,
                                  child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        FittedBox(
                                            child: outlined('$i', 16,
                                                stroke: 1.5)),
                                        Icon(
                                            i <= days
                                                ? Icons.check_circle
                                                : i == 14
                                                    ? Icons.card_giftcard
                                                    : Icons.lock_rounded,
                                            size: 16,
                                            color: Colors.white)
                                      ])))))
              ])),
        const SizedBox(height: 6),
        const SizedBox.square(dimension: 36, child: coin),
        Text(
            days == 14
                ? '+150 Coin masuk ke saldo!'
                : 'Hadiah hari ke-14: 150 Coin',
            textAlign: TextAlign.center),
        const SizedBox(height: 14),
        GameButton('Lanjutkan', Icons.play_arrow, close, lime: true)
      ]));
}
