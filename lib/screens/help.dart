import 'package:flutter/material.dart';
import '../characters.dart';
import '../extras.dart';
import '../theme.dart';
import '../widgets.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});
  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final msg = TextEditingController();
  bool busy = false;

  static const _faq = <(String, String)>[
    ('Bagaimana cara scan sampah?', 'Buka Beranda lalu tekan banner Tukar sampah jadi poin. Arahkan kamera ke satu jenis sampah dan tekan Pindai. AI akan menampilkan jenis, kondisi, estimasi berat, dan estimasi poin. Pastikan objek jelas dan cahaya cukup.'),
    ('Seberapa akurat estimasi berat?', 'Berat hanyalah perkiraan dari ukuran objek di foto. Kamu bisa mengubahnya di langkah pertama Request Pickup.'),
    ('Bagaimana cara request pickup?', 'Setelah scan, tekan Lanjut Pickup. Atau buka menu Pickup di Beranda. Pilih jenis dan berat, tentukan lokasi dan jadwal, lalu konfirmasi.'),
    ('Kapan poin masuk?', 'Poin masuk ke Eco-Wallet setelah pickup selesai, yaitu saat sampah ditandai diterima.'),
    ('Bagaimana mencairkan poin?', 'Buka tab Dompet, tekan Cairkan ke e-wallet, lalu pilih GoPay, OVO, atau DANA dan jumlah poin. Nilainya 100 poin sama dengan Rp1.000. Saat ini permintaan pencairan baru dicatat, pembayaran ke e-wallet belum terhubung.'),
    ('Bagaimana dengan data dan privasi?', 'Foto scan dikirim ke server hanya untuk dianalisis dan tidak disimpan oleh aplikasi ini. Data akun, riwayat, dan alamatmu tersimpan di database dan hanya bisa dibaca oleh akunmu sendiri.'),
    ('Bagaimana jika lupa kata sandi?', 'Fitur pemulihan kata sandi belum tersedia. Jika kamu masih bisa masuk, ganti lewat Profil, Edit Profil, lalu Ganti kata sandi.'),
  ];

  @override
  void dispose() {
    msg.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final m = msg.text.trim();
    if (m.length < 3) {
      toast(context, 'Tulis masukanmu terlebih dahulu');
      return;
    }
    setState(() => busy = true);
    final ok = await extras.sendFeedback(m);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) msg.clear();
    toast(context, ok ? 'Terima kasih, masukanmu terkirim' : 'Gagal mengirim. Periksa internet atau SQL Supabase.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Backdrop(
          child: SafeArea(
            child: Column(children: [
              const TopBar('Bantuan'),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
                  const SpeechRow(mood: Mood.happy, text: 'Ada yang bisa Piko bantu? Cek pertanyaan umum di bawah ini.'),
                  const Headline('Pertanyaan umum', hi: 'umum', size: 28),
                  const SizedBox(height: 14),
                  for (final f in _faq)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SoftCard(
                        padding: EdgeInsets.zero,
                        child: Theme(
                          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            expandedCrossAxisAlignment: CrossAxisAlignment.start,
                            title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                            children: [Text(f.$2, style: const TextStyle(color: C.muted, height: 1.45, fontSize: 13))],
                          ),
                        ),
                      ),
                    ),
                  const SectionTitle('Kirim masukan'),
                  AppField('Masukan atau kendala', icon: Icons.edit_note_rounded, controller: msg, maxLines: 4, hint: 'Ceritakan kendala atau saranmu'),
                  const SizedBox(height: 14),
                  PButton(busy ? 'Mengirim...' : 'Kirim Masukan', icon: Icons.send_rounded, onTap: busy ? null : _send),
                  const SizedBox(height: 22),
                  const SoftCard(
                    child: Row(children: [
                      Icon(Icons.info_outline_rounded, color: C.leaf),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text('EcoPick versi 1.0.0\nDibuat dengan Flutter dan Supabase.', style: TextStyle(color: C.muted, height: 1.4, fontWeight: FontWeight.w600, fontSize: 13)),
                      ),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
}
