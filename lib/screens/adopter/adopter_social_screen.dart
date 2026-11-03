import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inzynierka/models/person.dart';
import 'package:inzynierka/providers/auth_provider.dart';
import 'package:inzynierka/providers/person_provider.dart';
import 'package:inzynierka/providers/post_provider.dart';
import 'package:inzynierka/utils/lookup.dart';
import 'package:inzynierka/utils/post_actions.dart';
import 'package:inzynierka/widgets/post_card.dart';

class AdopterSocialScreen extends ConsumerWidget {
  const AdopterSocialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(approvedPostsProvider);
    final personsAsync = ref.watch(personListProvider);
    final currentPersonId = ref.watch(currentPersonProvider).value?.id;

    return postsAsync.when(
      data: (posts) {
        if (posts.isEmpty) {
          return const Center(child: Text('Brak jeszcze żadnych postów.'));
        }

        final persons = personsAsync.value ?? <Person>[];

        return RefreshIndicator(
          onRefresh: () => ref.refresh(approvedPostsProvider.future),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return PostCard(
                post: post,
                authorName: personName(persons, post.personId),
                canDelete: post.personId == currentPersonId,
                onDelete: () => deleteOwnPost(context, ref, post.id),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Błąd podczas ładowania postów: $e')),
    );
  }
}