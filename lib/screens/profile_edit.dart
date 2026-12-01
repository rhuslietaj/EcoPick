import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../avatar.dart';
import '../extras.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'addresses.dart';
import 'change_password.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController name = TextEditingController(text: app.name);
  late final TextEditingController phone = TextEditingController(text: app.phone);
  bool busy = false, photoBusy = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource src) async {
    XFile? f;
    try {
      f = await ImagePicker().pickImage(source: src, maxWidth: 600, maxHeight: 600, imageQuality: 85);
    } catch (_) {
      if (mounted) toast(context, 'Kamera atau galeri tidak bisa dibuka. Periksa izin aplikasi.');
      return;
    }
    if (f == null) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    setState(() => photoBusy = true);
    final ok = await extras.setAvatar(bytes);
    if (!mounted) return;
    setState(() => photoBusy = false);
    toast(context, ok ? 'Foto profil diperbarui' : 'Foto tampil sementara, tapi gagal diunggah. Periksa internet atau SQL Supabase.');
  }

  void _photoMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
        decoration: const BoxDecoration(color: C.sage, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 18),
          Align(alignment: Alignment.centerLeft, child: Text('Foto profil', style: disp(22))),
          const SizedBox(height: 14),
          _opt(ctx, Icons.photo_camera_rounded, 'Ambil foto', () => _pickPhoto(ImageSource.camera)),
          _opt(ctx, Icons.photo_library_rounded, 'Pilih dari galeri', () => _pickPhoto(ImageSource.gallery)),
          _opt(ctx, Icons.delete_outline_rounded, 'Hapus foto', () => extras.removeAvatar(), danger: true),
        ]),
      ),
    );
  }

  Widget _opt(BuildContext ctx, IconData icon, String label, VoidCallback onTap, {bool danger = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SoftCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          onTap: () {
            Navigator.pop(ctx);
            onTap();
          },
          child: Row(children: [
            Icon(icon, color: danger ? C.danger : C.leaf),
            const SizedBox(width: 14),
            Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: danger ? C.danger : C.ink)),
          ]),
        ),
      );

  Future<void> _save() async {
    final n = name.text.trim();
    final p = phone.text.trim();
    if (n.isEmpty) {
      toast(context, 'Nama tidak boleh kosong');
      return;
    }
    if (p.isNotEmpty && !RegExp(r'^\+?[0-9]{8,15}$').hasMatch(p)) {
      toast(context, 'Nomor telepon tidak valid (8 sampai 15 angka)');
      return;
    }
    setState(() => busy = true);
    final ok = await app.updateProfile(newName: n, newPhone: p, newAddress: app.address);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) {
      toast(context, 'Profil berhasil diperbarui');
      Navigator.pop(context);
    } else {
      toast(context, 'Gagal menyimpan. Periksa internet, atau jalankan SQL pembaruan di Supabase.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Backdrop(
          child: SafeArea(
            child: Column(children: [
              const TopBar('Edit Profil'),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
                  Center(
                    child: GestureDetector(
                      onTap: photoBusy ? null : _photoMenu,
                      child: SizedBox(
                        width: 124,
                        height: 124,
                        child: Stack(children: [
                          const Positioned.fill(child: Center(child: UserAvatar(size: 112))),
                          Positioned(
                            right: 2,
                            bottom: 2,
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(color: C.forest, shape: BoxShape.circle),
                              child: photoBusy
                                  ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2.5, color: C.lime))
                                  : const Icon(Icons.photo_camera_rounded, color: C.lime, size: 18),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  AppField('Nama lengkap', icon: Icons.person_outline_rounded, controller: name, hint: 'Nama kamu'),
                  const SizedBox(height: 16),
                  AppField('Nomor telepon', icon: Icons.phone_outlined, controller: phone, keyboard: TextInputType.phone, hint: '08xxxxxxxxxx'),
                  const SizedBox(height: 16),
                  ListenableBuilder(
                    listenable: app,
                    builder: (_, __) => SoftCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      onTap: () => Navigator.push(context, fade(const AddressesScreen())),
                      child: Row(children: [
                        const Icon(Icons.place_outlined, color: C.leaf, size: 21),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Alamat utama', style: TextStyle(color: C.muted, fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(app.address, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                          ]),
                        ),
                        const Pill('Kelola'),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoftCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(children: [
                      const Icon(Icons.mail_outline_rounded, color: C.muted, size: 21),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Email', style: TextStyle(color: C.muted, fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(app.email.isEmpty ? '-' : app.email, style: const TextStyle(fontWeight: FontWeight.w700)),
                        ]),
                      ),
                      const Pill('Tetap', bg: C.sage, fg: C.muted),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  SoftCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    onTap: () => Navigator.push(context, fade(const ChangePasswordScreen())),
                    child: const Row(children: [
                      Icon(Icons.lock_outline_rounded, color: C.leaf, size: 21),
                      SizedBox(width: 12),
                      Expanded(child: Text('Ganti kata sandi', style: TextStyle(fontWeight: FontWeight.w700))),
                      Icon(Icons.chevron_right_rounded, color: C.muted),
                    ]),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: PButton(busy ? 'Menyimpan...' : 'Simpan Perubahan', icon: Icons.check_rounded, onTap: busy ? null : _save),
              ),
            ]),
          ),
        ),
      );
}
