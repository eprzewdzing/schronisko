import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inzynierka/constants/animal_options.dart';
import 'package:inzynierka/constants/kennel_options.dart';
import 'package:inzynierka/models/animal.dart';
import 'package:inzynierka/models/kennel.dart';
import 'package:inzynierka/models/room.dart';
import 'package:inzynierka/providers/animal_provider.dart';
import 'package:inzynierka/providers/kennel_provider.dart';
import 'package:inzynierka/screens/staff/staff_kennel_detail_screen.dart';
import 'package:inzynierka/utils/kennel_occupancy.dart';
import 'package:inzynierka/widgets/staff/staff_plan_grid.dart';
import 'package:inzynierka/widgets/staff/staff_kennel_tile.dart';

class StaffRoomScreen extends ConsumerWidget {
  final Room room;

  const StaffRoomScreen({super.key, required this.room});

  void _showKennelSheet(
      BuildContext context,
      Kennel kennel,
      List<Animal> occupants,
      ) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Boks ${kennel.number}',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Zajęte ${occupants.length}/${kennel.capacity}  ·  '
                    '${technicalStatusLabels[kennel.technicalStatus] ?? kennel.technicalStatus}',
              ),
              const SizedBox(height: 8),
              if (occupants.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('Boks jest pusty'),
                )
              else
                ...occupants.map(
                      (animal) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.pets_outlined),
                    title: Text(animal.name),
                    subtitle: Text(speciesLabels[animal.species] ?? animal.species),
                  ),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            StaffKennelDetailScreen(kennel: kennel),
                      ),
                    );
                  },
                  child: const Text('Szczegóły boksu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kennelsAsync = ref.watch(kennelListProvider);
    final animalsAsync = ref.watch(animalListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(room.name)),
      body: Builder(
        builder: (context) {
          if (kennelsAsync.hasError) {
            return Center(child: Text('Błąd podczas pobierania boksów: ${kennelsAsync.error}'));
          }
          if (animalsAsync.hasError) {
            return Center(child: Text('Błąd podczas pobierania zwierząt: ${animalsAsync.error}'));
          }

          final allKennels = kennelsAsync.valueOrNull;
          final animals = animalsAsync.valueOrNull;

          if (allKennels == null || animals == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final kennels = allKennels.where((k) => k.roomId == room.id).toList();
          final placed =
          kennels.where((k) => k.gridRow != null && k.gridCol != null).toList();
          final notPlaced =
          kennels.where((k) => k.gridRow == null || k.gridCol == null).toList();

          if (kennels.isEmpty) {
            return const Center(child: Text('Brak boksów w tym pomieszczeniu'));
          }

          final byKennel = groupAnimalsByKennel(animals);
          final total = kennels.fold<int>(0, (sum, k) => sum + k.capacity);
          final used = kennels.fold<int>(
            0,
                (sum, k) => sum + (byKennel[k.id]?.length ?? 0),
          );

          final rows = placed.isEmpty
              ? 1
              : placed.map((k) => k.gridRow! + 1).reduce(math.max);
          final cols = placed.isEmpty
              ? 1
              : math.max(2, placed.map((k) => k.gridCol! + 1).reduce(math.max));

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Zajęte miejsca: $used/$total',
                  textAlign: TextAlign.center,
                ),
              ),
              if (placed.isNotEmpty)
                StaffPlanFrame(
                  child: StaffPlanGrid(
                    rows: rows,
                    cols: cols,
                    maxCellSize: 130,
                    cells: placed.map((kennel) {
                      final occupants = byKennel[kennel.id] ?? [];
                      return StaffPlanCell(
                        row: kennel.gridRow!,
                        col: kennel.gridCol!,
                        child: StaffKennelTile(
                          kennel: kennel,
                          occupants: occupants,
                          onTap: () => _showKennelSheet(context, kennel, occupants),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              if (notPlaced.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'Boksy bez pozycji na planie: ${notPlaced.map((k) => k.number).join(', ')}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 16),
              const KennelLegend(),
            ],
          );
        },
      ),
    );
  }
}