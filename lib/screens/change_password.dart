import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException, UserAttributes;
import '../characters.dart';
import '../state.dart';
import '../supa.dart';
import '../theme.dart';
import '../widgets.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final oldC = TextEditingController();
  final newC = TextEditingController();
  final conC = TextEditingController();
  bool hide = true, busy = false;

  @override
  void dispose() {
    oldC.dispose();
    newC.dispose();
    conC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!supaConfigured) {
      toast(context, 'Ganti kata sandi hanya tersedia untuk akun yang terhubung ke Supabase.');
      return;
    }
    if (oldC.text.isEmpty || newC.text.isEmpty || conC.text.isEmpty) {
      toast(context, 'Lengkapi semua kolom');
      return;
    }
    if (newC.text.length < 6) {
      toast(context, 'Kata sandi baru minimal 6 karakter');
      return;
    }
    if (newC.text != conC.text) {
      toast(context, 'Konfirmasi kata sandi tidak sama');
      return;
    }
    if (newC.text == oldC.text) {
      toast(context, 'Kata sandi baru harus berbeda dari yang lama');
      return;
    }
    setState(() => busy = true);
    try {
      // Verifikasi kata sandi lama dengan masuk ulang, lalu ganti.
      await db.auth.signInWithPassword(email: app.email, password: oldC.text);
      await db.auth.updateUser(UserAttributes(password: newC.text));
      if (!mounted) return;
      toast(context, 'Kata sandi berhasil diganti');
      Navigator.pop(context);
    } on AuthException catch (e) {
      final m = e.message.toLowerCase();
      if (mounted) {
        toast(
          context,
          m.contains('invalid login')
              ? 'Kata sandi lama salah.'
              : (m.contains('different') || m.contains('same') ? 'Kata sandi baru harus berbeda dari yang lama.' : e.message),
        );
      }
    } catch (_) {
      if (mounted) toast(context, 'Gagal terhubung ke server. Periksa koneksi internet.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _eye() => IconButton(
        icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: C.muted),
        onPressed: () => setState(() => hide = !hide),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Backdrop(
          child: SafeArea(
            child: Column(children: [
              const TopBar('Ganti Kata Sandi'),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
                  const SpeechRow(kind: Kind.bino, mood: Mood.wink, text: 'Pakai kata sandi yang kuat dan jangan dibagikan ke siapa pun, ya.'),
                  const Headline('Amankan akunmu', hi: 'akunmu', size: 29),
                  const SizedBox(height: 18),
                  AppField('Kata sandi lama', icon: Icons.lock_outline_rounded, controller: oldC, obscure: hide, hint: 'Kata sandi saat ini', suffix: _eye()),
                  const SizedBox(height: 16),
                  AppField('Kata sandi baru', icon: Icons.lock_reset_rounded, controller: newC, obscure: hide, hint: 'Minimal 6 karakter'),
                  const SizedBox(height: 16),
                  AppField('Ulangi kata sandi baru', icon: Icons.lock_reset_rounded, controller: conC, obscure: hide, hint: 'Ketik ulang'),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: PButton(busy ? 'Memproses...' : 'Ganti Kata Sandi', icon: Icons.check_rounded, onTap: busy ? null : _save),
              ),
            ]),
          ),
        ),
      );
}
