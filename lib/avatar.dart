import 'package:flutter/material.dart';
import 'characters.dart';
import 'extras.dart';
import 'theme.dart';

/// Foto profil bulat. Bila belum ada foto, tampil karakter Piko.
class UserAvatar extends StatefulWidget {
  final double size;
  const UserAvatar({super.key, this.size = 112});
  @override
  State<UserAvatar> createState() => _UserAvatarState();
}

class _UserAvatarState extends State<UserAvatar> {
  @override
  void initState() {
    super.initState();
    extras.ensureLoaded();
  }

  Widget _face(double s) => Center(child: Mascot(mood: Mood.wink, size: s * .9));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: extras,
        builder: (_, __) {
          final s = widget.size;
          Widget inner;
          if (extras.avatarBytes != null) {
            inner = Image.memory(extras.avatarBytes!, fit: BoxFit.cover, width: s, height: s);
          } else if ((extras.avatarUrl ?? '').isNotEmpty) {
            inner = Image.network(extras.avatarUrl!, fit: BoxFit.cover, width: s, height: s, errorBuilder: (_, __, ___) => _face(s));
          } else {
            inner = _face(s);
          }
          return Container(
            width: s,
            height: s,
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: C.mint),
            child: inner,
          );
        },
      );
}
