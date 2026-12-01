// Data tambahan profil: foto, alamat tersimpan, pengaturan notifikasi, masukan.
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;
import 'state.dart';
import 'supa.dart';

class SavedAddress {
  final int id;
  final String label, address;
  final bool isDefault;
  const SavedAddress(this.id, this.label, this.address, this.isDefault);
}

class AppNotif {
  final String title, body, date, kind;
  const AppNotif(this.title, this.body, this.date, this.kind);
}

class Extras extends ChangeNotifier {
  Uint8List? avatarBytes;
  String? avatarUrl;
  List<SavedAddress> addresses = [];
  bool notifPickup = true, notifPoints = true, notifPromo = false;
  String? _uid;

  String get _cur => supaConfigured ? (db.auth.currentUser?.id ?? '') : 'local';
  bool get _online => supaConfigured && db.auth.currentUser != null;

  /// Memuat data bila belum dimuat atau pengguna berganti.
  Future<void> ensureLoaded() async {
    final u = _cur;
    if (_uid == u) return;
    _uid = u;
    avatarBytes = null;
    avatarUrl = null;
    addresses = [];
    await reload();
  }

  Future<void> reload() async {
    final sp = await SharedPreferences.getInstance();
    notifPickup = sp.getBool('n_pickup') ?? true;
    notifPoints = sp.getBool('n_points') ?? true;
    notifPromo = sp.getBool('n_promo') ?? false;
    if (_online) {
      final uid = db.auth.currentUser!.id;
      try {
        final p = await db.from('profiles').select('avatar_url').eq('id', uid).maybeSingle();
        avatarUrl = p?['avatar_url'] as String?;
      } catch (_) {}
      try {
        final rows = await db.from('addresses').select().order('is_default', ascending: false).order('created_at', ascending: true);
        addresses = [
          for (final r in rows) SavedAddress((r['id'] as num).toInt(), r['label'] as String, r['address'] as String, r['is_default'] == true),
        ];
      } catch (_) {}
    } else {
      final raw = sp.getString('addresses');
      if (raw == null) {
        addresses = [SavedAddress(0, 'Rumah', app.address, true)];
      } else {
        final list = jsonDecode(raw) as List;
        addresses = [
          for (var i = 0; i < list.length; i++) SavedAddress(i, list[i]['label'] as String, list[i]['address'] as String, list[i]['default'] == true),
        ];
      }
    }
    notifyListeners();
  }

  Future<void> _saveLocal() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('addresses', jsonEncode([for (final a in addresses) {'label': a.label, 'address': a.address, 'default': a.isDefault}]));
  }

  // ------------------------------------------------------------ alamat
  Future<bool> addAddress(String label, String address) async {
    final first = addresses.isEmpty;
    if (_online) {
      try {
        await db.from('addresses').insert({'label': label, 'address': address, 'is_default': first});
        await reload();
      } catch (_) {
        return false;
      }
    } else {
      addresses = [...addresses, SavedAddress(addresses.length, label, address, first)];
      await _saveLocal();
      notifyListeners();
    }
    if (first) await app.updateProfile(newName: app.name, newPhone: app.phone, newAddress: address);
    return true;
  }

  Future<bool> setDefault(SavedAddress a) async {
    if (_online) {
      try {
        final uid = db.auth.currentUser!.id;
        await db.from('addresses').update({'is_default': false}).eq('user_id', uid);
        await db.from('addresses').update({'is_default': true}).eq('id', a.id);
        await reload();
      } catch (_) {
        return false;
      }
    } else {
      addresses = [for (final x in addresses) SavedAddress(x.id, x.label, x.address, x.id == a.id)];
      await _saveLocal();
      notifyListeners();
    }
    await app.updateProfile(newName: app.name, newPhone: app.phone, newAddress: a.address);
    return true;
  }

  Future<bool> deleteAddress(SavedAddress a) async {
    if (_online) {
      try {
        await db.from('addresses').delete().eq('id', a.id);
        await reload();
      } catch (_) {
        return false;
      }
    } else {
      final sisa = [for (final x in addresses) if (x.id != a.id) x];
      addresses = [for (var i = 0; i < sisa.length; i++) SavedAddress(i, sisa[i].label, sisa[i].address, sisa[i].isDefault)];
      await _saveLocal();
      notifyListeners();
    }
    if (a.isDefault && addresses.isNotEmpty) await setDefault(addresses.first);
    return true;
  }

  // ------------------------------------------------------------ foto profil
  Future<bool> setAvatar(Uint8List bytes) async {
    avatarBytes = bytes; // tampil langsung
    notifyListeners();
    if (!_online) return true; // mode demo: hanya di memori
    try {
      final uid = db.auth.currentUser!.id;
      final path = '$uid/avatar';
      final png = bytes.length > 3 && bytes[0] == 0x89 && bytes[1] == 0x50;
      await db.storage.from('avatars').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(upsert: true, contentType: png ? 'image/png' : 'image/jpeg'),
          );
      final url = '${db.storage.from('avatars').getPublicUrl(path)}?v=${DateTime.now().millisecondsSinceEpoch}';
      await db.from('profiles').upsert({'id': uid, 'avatar_url': url});
      avatarUrl = url;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> removeAvatar() async {
    avatarBytes = null;
    avatarUrl = null;
    notifyListeners();
    if (!_online) return;
    try {
      final uid = db.auth.currentUser!.id;
      await db.storage.from('avatars').remove(['$uid/avatar']);
      await db.from('profiles').update({'avatar_url': null}).eq('id', uid);
    } catch (_) {}
  }

  // ------------------------------------------------------------ notifikasi
  Future<void> setPref(String key, bool v) async {
    switch (key) {
      case 'n_pickup':
        notifPickup = v;
      case 'n_points':
        notifPoints = v;
      case 'n_promo':
        notifPromo = v;
    }
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(key, v);
    notifyListeners();
  }

  /// Notifikasi dalam aplikasi, disusun dari riwayat pickup dan transaksi.
  List<AppNotif> notifications() {
    final out = <AppNotif>[];
    if (notifPickup) {
      for (final r in app.history.take(8)) {
        out.add(r.status == 'Selesai'
            ? AppNotif('Pickup selesai', '${r.label} (${fmt(r.kg, dec: 1)} kg) sudah dijemput. +${r.points} poin masuk ke Eco-Wallet.', r.date, 'pickup')
            : AppNotif('Pickup dibatalkan', 'Permintaan ${r.label} dibatalkan. Kamu bisa membuat permintaan baru kapan saja.', r.date, 'cancel'));
      }
    }
    if (notifPoints) {
      for (final t in app.tx.where((t) => t.amount < 0).take(5)) {
        out.add(AppNotif('Pencairan dicatat', '${t.title}: ${fmt(t.amount.abs())} poin (Rp${fmt(t.amount.abs() * 10)}).', t.date, 'points'));
      }
    }
    if (notifPromo) {
      out.add(const AppNotif('Tips memilah', 'Bilas dan keringkan botol plastik sebelum dikumpulkan agar mudah didaur ulang.', 'Hari ini', 'tip'));
    }
    return out;
  }

  // ------------------------------------------------------------ masukan
  Future<bool> sendFeedback(String message) async {
    if (!_online) return true; // mode demo: tidak dikirim ke mana pun
    try {
      await db.from('feedback').insert({'message': message});
      return true;
    } catch (_) {
      return false;
    }
  }
}

final extras = Extras();
