import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inzynierka/providers/post_provider.dart';

Future<void> deleteOwnPost(
    BuildContext context,
    WidgetRef ref,
    String postId,
    ) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Usuń post'),
      content: const Text(
        'Czy na pewno chcesz usunąć ten post? Tej operacji nie można cofnąć.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Anuluj'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Usuń'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  try {
    await ref.read(postControllerProvider).delete(postId);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post został usunięty')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Błąd podczas usuwania: $e')),
      );
    }
  }
}