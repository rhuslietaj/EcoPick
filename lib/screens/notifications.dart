import 'package:flutter/material.dart';
import '../characters.dart';
import '../extras.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    extras.ensureLoaded();
  }

  static (IconData, Color, Color) _style(String kind) {
    switch (kind) {
      case 'pickup':
        return (Icons.local_shipping_rounded, C.mint, C.pine);
      case 'cancel':
        return (Icons.cancel_outlined, const Color(0xFFFBE3E1), C.danger);
      case 'points':
        return (Icons.account_balance_wallet_rounded, C.sunSoft, const Color(0xFF9A6B00));
      default:
        return (Icons.lightbulb_outline_rounded, C.sunSoft, const Color(0xFF9A6B00));
    }
  }

  Widget _switch(String title, String sub, bool value, String key) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(sub, style: const TextStyle(color: C.muted, fontSize: 12, height: 1.3)),
            ]),
          ),
          Switch(value: value, onChanged: (v) => extras.setPref(key, v)),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Backdrop(
          child: SafeArea(
            child: Column(children: [
              const TopBar('Notifikasi'),
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge([extras, app]),
                  builder: (_, __) {
                    final items = extras.notifications();
                    return ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
                      const Headline('Pusat notifikasi', hi: 'notifikasi', size: 30),
                      const SizedBox(height: 16),
                      SoftCard(
                        child: Column(children: [
                          _switch('Status pickup', 'Pickup selesai atau dibatalkan', extras.notifPickup, 'n_pickup'),
                          const Divider(color: C.line, height: 18),
                          _switch('Poin dan dompet', 'Pencairan dan perubahan saldo', extras.notifPoints, 'n_points'),
                          const Divider(color: C.line, height: 18),
                          _switch('Tips dan info', 'Panduan memilah sampah', extras.notifPromo, 'n_promo'),
                        ]),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(4, 10, 4, 0),
                        child: Text(
                          'Notifikasi ini tampil di dalam aplikasi. Notifikasi ke layar kunci HP memerlukan layanan tambahan dan belum tersedia.',
                          style: TextStyle(color: C.muted, fontSize: 11.5, height: 1.4),
                        ),
                      ),
                      const SectionTitle('Terbaru'),
                      if (items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Center(
                            child: Column(children: [
                              Mascot(kind: Kind.bino, mood: Mood.sad, size: 120),
                              SizedBox(height: 8),
                              Text('Belum ada notifikasi', style: TextStyle(color: C.muted, fontWeight: FontWeight.w700)),
                            ]),
                          ),
                        ),
                      for (final n in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SoftCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(color: _style(n.kind).$2, borderRadius: BorderRadius.circular(16)),
                                child: Icon(_style(n.kind).$1, color: _style(n.kind).$3),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [
                                    Expanded(child: Text(n.title, style: disp(17))),
                                    Text(n.date, style: const TextStyle(color: C.muted, fontSize: 11.5)),
                                  ]),
                                  const SizedBox(height: 4),
                                  Text(n.body, style: const TextStyle(color: C.muted, fontSize: 12.5, height: 1.35)),
                                ]),
                              ),
                            ]),
                          ),
                        ),
                    ]);
                  },
                ),
              ),
            ]),
          ),
        ),
      );
}
