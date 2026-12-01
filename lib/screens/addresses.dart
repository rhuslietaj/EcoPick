import 'package:flutter/material.dart';
import '../characters.dart';
import '../extras.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

IconData _iconFor(String label) {
  switch (label) {
    case 'Rumah':
      return Icons.home_rounded;
    case 'Kantor':
      return Icons.business_rounded;
    case 'Kos':
      return Icons.apartment_rounded;
    default:
      return Icons.place_rounded;
  }
}

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});
  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  @override
  void initState() {
    super.initState();
    extras.ensureLoaded();
  }

  void _add() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const _AddSheet(),
      );

  Future<void> _menu(String v, SavedAddress a) async {
    final ok = v == 'default' ? await extras.setDefault(a) : await extras.deleteAddress(a);
    if (!mounted) return;
    toast(context, ok ? (v == 'default' ? 'Alamat utama diperbarui' : 'Alamat dihapus') : 'Gagal. Periksa internet atau SQL Supabase.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Backdrop(
          child: SafeArea(
            child: Column(children: [
              const TopBar('Alamat Tersimpan'),
              Expanded(
                child: ListenableBuilder(
                  listenable: extras,
                  builder: (_, __) => ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
                    const SpeechRow(kind: Kind.bino, mood: Mood.wink, text: 'Simpan alamat yang sering dipakai biar pickup lebih cepat.'),
                    if (extras.addresses.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Center(
                          child: Column(children: [
                            Mascot(kind: Kind.bino, mood: Mood.sad, size: 130),
                            SizedBox(height: 8),
                            Text('Belum ada alamat tersimpan', style: TextStyle(color: C.muted, fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ),
                    for (final a in extras.addresses)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SoftCard(
                          padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
                          child: Row(children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(color: C.mint, borderRadius: BorderRadius.circular(16)),
                              child: Icon(_iconFor(a.label), color: C.pine),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Text(a.label, style: disp(18)),
                                  if (a.isDefault) ...[const SizedBox(width: 8), const Pill('Utama')],
                                ]),
                                const SizedBox(height: 4),
                                Text(a.address, style: const TextStyle(color: C.muted, fontSize: 12.5, height: 1.35)),
                              ]),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (v) => _menu(v, a),
                              itemBuilder: (_) => [
                                if (!a.isDefault) const PopupMenuItem(value: 'default', child: Text('Jadikan utama')),
                                const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                              ],
                            ),
                          ]),
                        ),
                      ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: PButton('Tambah Alamat', icon: Icons.add_location_alt_rounded, onTap: _add),
              ),
            ]),
          ),
        ),
      );
}

class _AddSheet extends StatefulWidget {
  const _AddSheet();
  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  String label = 'Rumah';
  final addr = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    addr.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final a = addr.text.trim();
    if (a.length < 8) {
      toast(context, 'Tulis alamat selengkapnya');
      return;
    }
    setState(() => busy = true);
    final ok = await extras.addAddress(label, a);
    if (!mounted) return;
    setState(() => busy = false);
    Navigator.pop(context);
    toast(context, ok ? 'Alamat disimpan' : 'Gagal menyimpan. Periksa internet atau SQL Supabase.');
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          decoration: const BoxDecoration(color: C.sage, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(4)))),
            const SizedBox(height: 18),
            Text('Tambah alamat', style: disp(22)),
            const SizedBox(height: 16),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final l in ['Rumah', 'Kantor', 'Kos', 'Lainnya']) ChoiceTag(l, label == l, () => setState(() => label = l)),
            ]),
            const SizedBox(height: 16),
            AppField('Alamat lengkap', icon: Icons.place_outlined, controller: addr, maxLines: 2, hint: 'Jalan, nomor, kelurahan'),
            const SizedBox(height: 18),
            PButton(busy ? 'Menyimpan...' : 'Simpan Alamat', onTap: busy ? null : _save),
          ]),
        ),
      );
}

/// Pilihan cepat alamat tersimpan, dipakai di langkah lokasi pada Request Pickup.
class SavedAddressChips extends StatefulWidget {
  final void Function(String address) onPick;
  const SavedAddressChips({super.key, required this.onPick});
  @override
  State<SavedAddressChips> createState() => _SavedAddressChipsState();
}

class _SavedAddressChipsState extends State<SavedAddressChips> {
  @override
  void initState() {
    super.initState();
    extras.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([extras, app]),
        builder: (_, __) {
          if (extras.addresses.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Alamat tersimpan', style: TextStyle(fontWeight: FontWeight.w700, color: C.pine, fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final a in extras.addresses) ChoiceTag(a.label, app.address == a.address, () => widget.onPick(a.address)),
              ]),
            ]),
          );
        },
      );
}
