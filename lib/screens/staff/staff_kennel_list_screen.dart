import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inzynierka/models/animal.dart';
import 'package:inzynierka/providers/animal_provider.dart';
import 'package:inzynierka/providers/auth_provider.dart';
import 'package:inzynierka/providers/kennel_provider.dart';
import 'package:inzynierka/screens/staff/staff_kennel_detail_screen.dart';
import 'package:inzynierka/screens/staff/staff_kennel_form_screen.dart';
import 'package:inzynierka/widgets/staff/staff_kennel_card.dart';
import 'package:inzynierka/widgets/staff/staff_shelter_map.dart';

enum _KennelView { map, list }

const Map<_KennelView, String> _kennelViewLabels = {
  _KennelView.map: 'Mapa',
  _KennelView.list: 'Lista',
};

class StaffKennelListScreen extends ConsumerStatefulWidget {
  const StaffKennelListScreen({super.key});

  @override
  ConsumerState<StaffKennelListScreen> createState() =>
      _StaffKennelListScreenState();
}

class _StaffKennelListScreenState extends ConsumerState<StaffKennelListScreen> {
  _KennelView _view = _KennelView.map;

  Animal? _findOccupant(List<Animal> animals, String kennelId) {
    for (final animal in animals) {
      if (animal.kennelId == kennelId) return animal;
    }
    return null;
  }

  Widget _buildList() {
    final kennelsAsync = ref.watch(kennelListProvider);
    final animalsAsync = ref.watch(animalListProvider);

    return kennelsAsync.when(
      data: (kennels) {
        return animalsAsync.when(
          data: (animals) {
            if (kennels.isEmpty) {
              return const Center(child: Text('Brak boksów w bazie'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: kennels.length,
              itemBuilder: (context, index) {
                final kennel = kennels[index];
                final occupant = _findOccupant(animals, kennel.id);
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            StaffKennelDetailScreen(kennel: kennel),
                      ),
                    );
                  },
                  child: StaffKennelCard(kennel: kennel, occupant: occupant),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Text('Błąd podczas pobierania zwierząt: $error'),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Text('Błąd podczas pobierania boksów: $error'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isManager = ref.watch(isManagerProvider);

    return Scaffold(
      floatingActionButton: isManager
          ? FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const StaffKennelFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: SegmentedButton<_KennelView>(
              segments: _kennelViewLabels.entries
                  .map((entry) => ButtonSegment(
                value: entry.key,
                label: Text(entry.value),
              ))
                  .toList(),
              selected: {_view},
              onSelectionChanged: (selection) {
                setState(() => _view = selection.first);
              },
            ),
          ),
          Expanded(
            child: _view == _KennelView.map
                ? const StaffShelterMap()
                : _buildList(),
          ),
        ],
      ),
    );
  }
}