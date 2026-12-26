import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'art.dart';
import 'android_ads.dart';
import 'ad_slots.dart';
import 'hints.dart';
import 'design.dart';
import 'progress.dart';

export 'audio.dart';
import 'audio.dart';

const adReward = Progress.adReward;
const adLabel = 'Tonton Iklan  +$adReward Coin';

const products = [
  (
    name: 'Saldo DANA Rp1.000',
    price: '800',
    icon: Icons.account_balance_wallet,
    fields: ['Nomor DANA', 'Atas nama']
  ),
  (
    name: 'Google Play Rp2.000',
    price: '1.750',
    icon: Icons.play_arrow_rounded,
    fields: ['Nomor WhatsApp']
  ),
  (
    name: 'Voucher aplikasi premium',
    price: '5.000',
    icon: Icons.workspace_premium,
    fields: ['Email akun', 'Nomor WhatsApp']
  ),
  (
    name: 'Pulsa Rp10.000',
    price: '10.000',
    icon: Icons.phone_android,
    fields: ['Nomor tujuan', 'Operator']
  ),
];

Widget _emblem(String name) {
  final index = products.indexWhere((item) => item.name == name);
  if (index >= 0) return productIcons[index];
  if (name == 'Pengaturan') return gearRound;
  return Icon(
      switch (name) {
        'Hint' || 'Iklan Reward' => Icons.ondemand_video_rounded,
        'LEVEL COMPLETED' => Icons.stars_rounded,
        'Cara bermain' => Icons.help_rounded,
        'Keluar?' => Icons.logout_rounded,
        _ => Icons.replay_rounded
      },
      color: Colors.white,
      size: 31,
      shadows: const [Shadow(color: ink, blurRadius: 3, offset: Offset(0, 2))]);
}

class FoamPanel extends StatelessWidget {
  const FoamPanel(
      {required this.name, required this.content, this.close, super.key});
  final String name;
  final Widget content;
  final VoidCallback? close;
  @override
  Widget build(BuildContext context) =>
      Stack(alignment: Alignment.topCenter, children: [
        Padding(
            padding: const EdgeInsets.only(top: 26, bottom: 7),
            child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(27),
                    gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xffa7ffff),
                          Color(0xff0ab6ff),
                          Color(0xff0258da),
                          Color(0xff51eaff)
                        ]),
                    border: Border.all(color: navy, width: 2),
                    boxShadow: const [
                      BoxShadow(color: navy, offset: Offset(0, 5)),
                      BoxShadow(
                          color: Colors.black38,
                          blurRadius: 18,
                          offset: Offset(0, 8))
                    ]),
                child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(10, 42, 10, 14),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(19),
                        border: Border.all(color: Colors.white, width: 3),
                        gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white,
                              Color(0xffebf2ff),
                              Color(0xffd0e7ff)
                            ])),
                    child: content))),
        const Positioned(
            left: 0,
            top: 0,
            child: SizedBox.square(
                dimension: 45, child: CustomPaint(painter: Spray()))),
        Positioned(
            right: close == null ? 0 : 34,
            top: 0,
            child: Transform.flip(
                flipX: true,
                child: const SizedBox.square(
                    dimension: 45, child: CustomPaint(painter: Spray())))),
        Positioned(
            left: 22,
            right: close == null ? 22 : 52,
            top: 2,
            child: SizedBox(
                height: 61,
                child: name == 'Store'
                    ? const Center(
                        child:
                            Slice(Sheet.store, 235, 101, 732, 200, radius: 100))
                    : Shine(
                        radius: 28,
                        child: Padding(
                            padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
                            child: Row(children: [
                              SizedBox.square(
                                  dimension: 42, child: _emblem(name)),
                              const SizedBox(width: 4),
                              Expanded(
                                  child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: outlined(
                                          switch (name) {
                                            'Voucher aplikasi premium' =>
                                              'Voucher aplikasi\npremium',
                                            'Google Play Rp2.000' =>
                                              'Google Play\nRp2.000',
                                            'Saldo DANA Rp1.000' =>
                                              'Saldo DANA\nRp1.000',
                                            'Pulsa Rp10.000' =>
                                              'Pulsa\nRp10.000',
                                            _ => name
                                          },
                                          name.length > 14 ? 20 : 25,
                                          stroke: 2)))
                            ]))))),
        if (close != null)
          Positioned(
              right: 0,
              top: 10,
              child: SizedBox.square(
                  dimension: 48,
                  child: PictureButton('Tutup', cross, close, pad: 2)))
      ]);
}

Future<T?> panel<T>(BuildContext context, String name, List<Widget> Function(BuildContext, StateSetter) body) =>
    showDialog<T>(
        context: context,
        builder: (ctx) => ModalRoute.isCurrentOf(ctx) == false
            ? const SizedBox.shrink()
            : StatefulBuilder(
                builder: (ctx, refresh) => Theme(
                    data: ThemeData.light(useMaterial3: true).copyWith(
                        colorScheme: ColorScheme.fromSeed(seedColor: ink)),
                    child: Dialog(
                        insetPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 12),
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        surfaceTintColor: Colors.transparent,
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: SingleChildScrollView(child: FoamPanel(name: name, close: () => Navigator.pop(ctx), content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: body(ctx, refresh)))))))));

Widget note(String text) => Container(
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
        color: const Color(0xffdaedff),
        border: Border.all(color: const Color(0xff85b4ed)),
        borderRadius: BorderRadius.circular(14)),
    child: Row(children: [
      const Icon(Icons.info_rounded, color: Color(0xff0057d9)),
      const SizedBox(width: 6),
      Expanded(
          child: Text(text,
              style: const TextStyle(
                  color: ink, fontWeight: FontWeight.w700, fontSize: 13)))
    ]));

Future<bool> confirm(
        BuildContext context, String title, String question) async =>
    await panel<bool>(
        context,
        title,
        (ctx, _) => [
              Text(question,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: ink, fontWeight: FontWeight.w800, fontSize: 17)),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                    child: GameButton(
                        'Batal', Icons.close, () => Navigator.pop(ctx, false))),
                const SizedBox(width: 9),
                Expanded(
                    child: GameButton(
                        'Ya', Icons.check, () => Navigator.pop(ctx, true),
                        lime: true))
              ])
            ]) ??
    false;

void product(BuildContext context, int i) {
  final item = products[i];
  panel<void>(
      context,
      item.name,
      (ctx, _) => [
            for (final field in item.fields) ...[
              if (field == 'Operator')
                Semantics(
                    label: 'Telkomsel, Tri, IM3, Axis, XL, Smartfren',
                    child: const Slice(Sheet.products, 817, 751, 644, 91,
                        radius: 15))
              else
                Row(children: [
                  Expanded(
                      flex: 5,
                      child: Text(field,
                          style: const TextStyle(
                              color: ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w900))),
                  const SizedBox(width: 5),
                  Expanded(
                      flex: 6,
                      child: Container(
                          height: 35,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 9),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                  color: const Color(0xff3474c8), width: 1.6)),
                          child: const Icon(Icons.lock_outline,
                              size: 16, color: Colors.blueGrey)))
                ]),
              const SizedBox(height: 10)
            ],
            Row(children: [
              Expanded(child: note('Penukaran belum tersedia.')),
              const SizedBox(width: 7),
              const FilledButton(onPressed: null, child: Text('Kirim'))
            ])
          ]);
}

Widget wallet(Progress p) => SizedBox(
    height: 36,
    child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Shine(
            radius: 19,
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const SizedBox.square(dimension: 24, child: coin),
                  const SizedBox(width: 5),
                  outlined('${p.coins} Coin', 16, stroke: 1.5)
                ])))));

void store(BuildContext context, Progress p) {
  panel<void>(
      context,
      'Store',
      (ctx, _) => [
            wallet(p),
            for (int i = 0; i < products.length; i++)
              Press(
                  child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      elevation: 1,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: const BorderSide(
                              color: Color(0xff9abfea), width: 1.5)),
                      child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: () => product(ctx, i),
                          child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 7),
                              child: Row(children: [
                                SizedBox.square(
                                    dimension: 34, child: productIcons[i]),
                                const SizedBox(width: 5),
                                Expanded(
                                    child: Text(products[i].name,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            height: 1.1,
                                            color: ink,
                                            fontWeight: FontWeight.w900))),
                                const SizedBox(width: 3),
                                Container(
                                    width: 76,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 6, horizontal: 3),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: const Color(0xffe0efff),
                                        border: Border.all(
                                            color: const Color(0xff79abef))),
                                    child: Row(children: [
                                      const SizedBox.square(
                                          dimension: 16, child: coin),
                                      const SizedBox(width: 2),
                                      Expanded(
                                          child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: outlined(
                                                  products[i].price, 15,
                                                  color:
                                                      const Color(0xffffe449),
                                                  edge: const Color(0xff842200),
                                                  stroke: 1)))
                                    ])),
                                const SizedBox(width: 5),
                                Shine(
                                    colors: leaf,
                                    radius: 13,
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 9, vertical: 9),
                                        child: outlined('Lihat', 14,
                                            edge: const Color(0xff0c6824))))
                              ]))))),
            const SizedBox(height: 7),
            const Text('Penukaran belum aktif',
                textAlign: TextAlign.center,
                style: TextStyle(color: navy, fontWeight: FontWeight.bold))
          ]);
}

Widget toggle(Progress p, bool music, StateSetter refresh) {
  final value = music ? p.music : p.effects;
  void set(bool on) {
    refresh(() {
      p.prefs.setBool(music ? 'music' : 'effects', on);
    });
    audio.invokeMethod<void>(music ? 'music' : 'effects', on);
    if (!music && on) audio.invokeMethod<void>('tap');
  }

  return Press(
      child: Semantics(
          toggled: value,
          child: Row(children: [
            Expanded(
                child: InkWell(
                    onTap: () => set(!value),
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 54),
                        child: Row(children: [
                          SizedBox(
                              width: 34,
                              child: music
                                  ? const Slice(
                                      Sheet.settings, 110, 421, 110, 106,
                                      radius: 18)
                                  : const Slice(
                                      Sheet.settings, 107, 555, 126, 101,
                                      radius: 15)),
                          const SizedBox(width: 6),
                          Expanded(
                              child: Text(music ? 'Musik' : 'Sound Effect',
                                  style: const TextStyle(
                                      color: ink,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16)))
                        ])))),
            Container(
                width: 110,
                height: 43,
                decoration: BoxDecoration(
                    color: const Color(0xffdeecff),
                    borderRadius: BorderRadius.circular(25),
                    border:
                        Border.all(color: const Color(0xff9ab3e6), width: 2)),
                child: Row(children: [
                  for (final option in [true, false])
                    Expanded(
                        child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => set(option),
                            child: option == value
                                ? Shine(
                                    colors: option ? leaf : ocean,
                                    radius: 19,
                                    child: Center(
                                        child: outlined(
                                            option ? 'ON' : 'OFF', 16)))
                                : Center(
                                    child: Text(option ? 'ON' : 'OFF',
                                        style: const TextStyle(
                                            color: ink,
                                            fontWeight: FontWeight.w900)))))
                ]))
          ])));
}

void settings(BuildContext context, Progress p, [AdProvider? provider]) {
  bool waiting = false;
  panel<void>(context, 'Pengaturan', (ctx, refresh) {
    final items = <(String, VoidCallback)>[
      ('Store', () => store(ctx, p)),
      (
        'Bantuan',
        () => panel<void>(
            ctx,
            'Cara bermain',
            (c, _) => [
                  const Text(
                      '1. Ketuk tabung berisi air, lalu ketuk tujuan. Ketuk tabung asal lagi untuk membatalkan.\n\n2. Tuang ke tabung mana pun yang masih muat, termasuk ke atas warna berbeda. Maksimal 3 lapisan.\n\n3. Isi setiap tabung dengan 3 lapisan sewarna. Tabung kosong boleh dibiarkan kosong.\n\nHint menunjukkan asal dan tujuan. Setelah 3 Hint terpakai, tunggu 10 menit atau tonton iklan untuk 1 Hint tambahan. Undo mengembalikan satu langkah. Reset mengulang level.\n\nRaih 3 bintang sesuai target, 2 jika lebih 1–2 langkah, atau 1 jika lebih banyak. Hadiah level diberikan sekali. Mulai Level 31, raih 3 bintang untuk tambahan 10 Coin sekali per level. Setiap kelipatan 10 mulai Level 40 berpacu dengan waktu. Jika waktu habis, ulangi level tersebut.')
                ])
      ),
      (
        'Keluar',
        () async {
          if (await confirm(ctx, 'Keluar?', 'Progres tersimpan di HP ini.')) {
            SystemNavigator.pop();
          }
        }
      )
    ];
    return [
      toggle(p, true, refresh),
      const Divider(height: 1),
      toggle(p, false, refresh),
      const SizedBox(height: 7),
      Row(children: [
        for (int i = 0; i < 3; i++)
          Expanded(
              child:
                  PictureButton(items[i].$1, actions[i], items[i].$2, pad: 2))
      ]),
      const SizedBox(height: 10),
      GameButton(
          waiting ? 'Memuat iklan...' : adLabel, Icons.play_circle_fill_rounded,
          () async {
        if (waiting) return;
        refresh(() => waiting = true);
        final earned = provider is AndroidAds &&
            await provider.reward('coin',
                visible: () =>
                    ctx.mounted && ModalRoute.of(ctx)?.isCurrent == true);
        if (earned) await p.addAdReward();
        waiting = false;
        if (!ctx.mounted) return;
        refresh(() {});
        panel<void>(
            ctx,
            'Iklan Reward',
            (dialog, _) => [
                  Text(
                      earned
                          ? '+$adReward Coin'
                          : provider is AndroidAds
                              ? provider.message
                              : 'Iklan belum tersedia.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: navy,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  GameButton('Kembali', Icons.arrow_back_rounded,
                      () => Navigator.pop(dialog))
                ]);
      }, lime: true),
      if (provider is AndroidAds) _PrivacyOption(provider),
    ];
  });
}

class HintLabel extends StatefulWidget {
  const HintLabel(this.quota, {super.key, this.detail = false});
  final HintQuota quota;
  final bool detail;
  @override
  State<HintLabel> createState() => _HintLabelState();
}

class _HintLabelState extends State<HintLabel> {
  Timer? tick;
  void schedule() {
    tick?.cancel();
    if (widget.quota.left == 0) {
      tick = Timer(const Duration(seconds: 1), () {
        setState(() {});
        schedule();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    schedule();
  }

  @override
  void didUpdateWidget(HintLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    schedule();
  }

  @override
  void dispose() {
    tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.quota;
    if (!widget.detail) {
      return outlined(q.label, 18, edge: const Color(0xff812500));
    }
    return Text(
        q.left == 0
            ? '3 Hint kembali dalam ${q.label}'
            : '3 Hint sudah tersedia',
        textAlign: TextAlign.center,
        style: const TextStyle(
            color: navy, fontSize: 16, fontWeight: FontWeight.bold));
  }
}

Future<bool?> hintOffer(BuildContext context, HintQuota quota, int coins) =>
    panel<bool>(
        context,
        'Hint',
        (ctx, _) => [
              HintLabel(quota, detail: true),
              if (coins >= Progress.hintCost)
                GameButton('${Progress.hintCost} Coin untuk 1 Hint',
                    Icons.lightbulb, () => Navigator.pop(ctx, false)),
              const SizedBox(height: 14),
              GameButton('Tonton Iklan +1 Hint', Icons.play_circle_fill_rounded,
                  () => Navigator.pop(ctx, true),
                  lime: true),
            ]);

class _PrivacyOption extends StatefulWidget {
  const _PrivacyOption(this.provider);
  final AndroidAds provider;
  @override
  State<_PrivacyOption> createState() => _PrivacyOptionState();
}

class _PrivacyOptionState extends State<_PrivacyOption> {
  late final requiredBySdk = widget.provider.request('privacyRequired');
  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
      future: requiredBySdk,
      builder: (context, snapshot) => snapshot.data == true
          ? Press(
              child: IconButton(
                  tooltip: 'Pilihan privasi',
                  icon: const Icon(Icons.privacy_tip_outlined, color: navy),
                  onPressed: () async {
                    if (!await widget.provider.request('privacy') &&
                        context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Opsi privasi belum tersedia.')));
                    }
                  }))
          : const SizedBox.shrink());
}
