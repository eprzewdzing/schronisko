import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inzynierka/constants/animal_options.dart';
import 'package:inzynierka/constants/kennel_options.dart';
import 'package:inzynierka/models/animal.dart';
import 'package:inzynierka/models/kennel.dart';
import 'package:inzynierka/providers/animal_provider.dart';
import 'package:inzynierka/providers/auth_provider.dart';
import 'package:inzynierka/providers/kennel_provider.dart';
import 'package:inzynierka/screens/staff/staff_kennel_form_screen.dart';
import 'package:inzynierka/utils/kennel_occupancy.dart';

class StaffKennelDetailScreen extends ConsumerStatefulWidget {
  final Kennel kennel;

  const StaffKennelDetailScreen({super.key, required this.kennel});

  @override
  ConsumerState<StaffKennelDetailScreen> createState() =>
      _StaffKennelDetailScreenState();
}

class _StaffKennelDetailScreenState
    extends ConsumerState<StaffKennelDetailScreen> {
  late Kennel _kennel;

  @override
  void initState() {
    super.initState();
    _kennel = widget.kennel;
  }

  Future<void> _editKennel() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => StaffKennelFormScreen(kennel: _kennel),
      ),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _changeStatus() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Zmień stan techniczny'),
        children: technicalStatusLabels.entries.map((entry) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context, entry.key),
            child: Row(
              children: [
                if (entry.key == _kennel.technicalStatus)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(Icons.check, size: 18),
                  ),
                Text(entry.value),
              ],
            ),
          );
        }).toList(),
      ),
    );

    if (selected == null || selected == _kennel.technicalStatus || !mounted) {
      return;
    }

    try {
      await ref
          .read(kennelServiceProvider)
          .updateTechnicalStatus(_kennel.id, selected);
      ref.invalidate(kennelListProvider);

      if (mounted) {
        setState(() {
          _kennel = _kennel.copyWith(technicalStatus: selected);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd podczas zapisu: $e')),
        );
      }
    }
  }

  Future<void> _assignAnimal(
      List<Animal> animals,
      List<Animal> occupants,
      ) async {
    final candidates = assignableAnimals(animals, occupants);

    final selected = await showModalBottomSheet<Animal>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.6,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  'Przypisz do boksu ${_kennel.number}',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
              ),
              if (occupants.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'W boksie jest: ${speciesLabels[occupants.first.species] ?? occupants.first.species}. '
                        'Pokazano tylko zwierzęta tego gatunku.',
                    style: Theme.of(sheetContext).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 8),
              if (candidates.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Brak zwierząt bez boksu, które można tu przypisać',
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: candidates.map((animal) {
                      return ListTile(
                        leading: const Icon(Icons.pets_outlined),
                        title: Text(animal.name),
                        subtitle: Text(
                          '${speciesLabels[animal.species] ?? animal.species}'
                              ' · ${animalStatuses[animal.status] ?? animal.status}',
                        ),
                        onTap: () => Navigator.pop(sheetContext, animal),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || !mounted) return;

    try {
      await ref
          .read(animalServiceProvider)
          .updateAnimal(selected.id, {'kennel_id': _kennel.id});
      ref.invalidate(animalListProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${selected.name} przypisano do boksu ${_kennel.number}'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd podczas zapisu: $e')),
        );
      }
    }
  }

  Future<void> _unassignAnimal(Animal animal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Wypisać z boksu?'),
        content: Text('${animal.name} zostanie wypisany z boksu ${_kennel.number}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Wypisz'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref
          .read(animalServiceProvider)
          .updateAnimal(animal.id, {'kennel_id': null});
      ref.invalidate(animalListProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${animal.name} wypisano z boksu ${_kennel.number}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd podczas zapisu: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isManager = ref.watch(isManagerProvider);
    final animals = ref.watch(animalListProvider).valueOrNull;
    final occupants =
        animals?.where((a) => a.kennelId == _kennel.id).toList() ?? [];
    final isOccupied = occupants.isNotEmpty;
    final freeSlots = _kennel.capacity - occupants.length;
    final needsRepair = _kennel.technicalStatus == 'needs_repair';

    return Scaffold(
      appBar: AppBar(
        title: Text('Boks ${_kennel.number}'),
        actions: isManager
            ? [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editKennel,
          ),
        ]
            : null,
      ),
      floatingActionButton: isManager
          ? null
          : FloatingActionButton.extended(
        icon: const Icon(Icons.build_outlined),
        label: const Text('Zmień status'),
        onPressed: _changeStatus,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              isOccupied ? Icons.pets : Icons.home_outlined,
              color: needsRepair ? Colors.orange : null,
            ),
            title: Text('Boks ${_kennel.number}'),
            subtitle: Text(
              isOccupied
                  ? 'Zajęte ${occupants.length}/${_kennel.capacity}'
                  : 'Wolny (pojemność: ${_kennel.capacity})',
            ),
          ),
          ...occupants.map(
                (animal) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.pets_outlined),
              title: Text(animal.name),
              subtitle: Text(speciesLabels[animal.species] ?? animal.species),
              trailing: isManager
                  ? IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Wypisz z boksu',
                onPressed: () => _unassignAnimal(animal),
              )
                  : null,
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.build_outlined,
              color: needsRepair ? Colors.orange : null,
            ),
            title: Text(
              technicalStatusLabels[_kennel.technicalStatus] ??
                  _kennel.technicalStatus,
              style: TextStyle(color: needsRepair ? Colors.orange : null),
            ),
          ),
          if (isManager)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: FilledButton.icon(
                onPressed: animals != null && freeSlots > 0
                    ? () => _assignAnimal(animals, occupants)
                    : null,
                icon: const Icon(Icons.add),
                label: Text(
                  freeSlots > 0 ? 'Przypisz zwierzę' : 'Boks jest pełny',
                ),
              ),
            ),
          if (isManager)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: _changeStatus,
                icon: const Icon(Icons.build_outlined),
                label: const Text('Zmień stan techniczny'),
              ),
            ),
        ],
      ),
    );
  }
}