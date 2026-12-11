import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/library_entry.dart';
import '../providers/auth_provider.dart';
import '../providers/library_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _pickAvatar(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 512, imageQuality: 80);
    if (x == null) return;
    final ok = await auth.updateAvatar(File(x.path));
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(auth.error ?? 'Upload failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lib = context.watch<LibraryProvider>();
    final user = auth.user!;
    final finished = lib.byStatus(ReadingStatus.finished).length;
    final reading = lib.byStatus(ReadingStatus.reading).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(padding: const EdgeInsets.all(24), children: [
            Center(
              child: Stack(children: [
                CircleAvatar(
                  radius: 56,
                  backgroundImage:
                      user.photoURL != null ? NetworkImage(user.photoURL!) : null,
                  child: user.photoURL == null
                      ? const Icon(Icons.person, size: 56)
                      : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: IconButton.filled(
                    onPressed: auth.busy ? null : () => _pickAvatar(context),
                    icon: auth.busy
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.camera_alt, size: 18),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            Center(
                child: Text(user.displayName ?? 'Reader',
                    style: Theme.of(context).textTheme.headlineSmall)),
            Center(child: Text(user.email ?? '')),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: _Stat(label: 'Total', value: lib.entries.length)),
              Expanded(child: _Stat(label: 'Reading', value: reading)),
              Expanded(child: _Stat(label: 'Finished', value: finished)),
            ]),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () => context.read<AuthProvider>().signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(children: [
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: value),
              duration: const Duration(milliseconds: 500),
              builder: (_, v, __) =>
                  Text('$v', style: Theme.of(context).textTheme.headlineSmall),
            ),
            Text(label),
          ]),
        ),
      );
}
