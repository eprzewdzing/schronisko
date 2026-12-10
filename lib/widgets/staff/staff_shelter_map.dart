import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inzynierka/models/animal.dart';
import 'package:inzynierka/models/kennel.dart';
import 'package:inzynierka/models/room.dart';
import 'package:inzynierka/providers/animal_provider.dart';
import 'package:inzynierka/providers/kennel_provider.dart';
import 'package:inzynierka/providers/room_provider.dart';
import 'package:inzynierka/screens/staff/staff_room_screen.dart';
import 'package:inzynierka/utils/kennel_occupancy.dart';
import 'package:inzynierka/widgets/staff/staff_plan_grid.dart';

class StaffShelterMap extends ConsumerWidget {
  const StaffShelterMap({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(roomListProvider);
    final kennelsAsync = ref.watch(kennelListProvider);
    final animalsAsync = ref.watch(animalListProvider);

    if (roomsAsync.hasError) {
      return Center(child: Text('Błąd podczas pobierania pomieszczeń: ${roomsAsync.error}'));
    }
    if (kennelsAsync.hasError) {
      return Center(child: Text('Błąd podczas pobierania boksów: ${kennelsAsync.error}'));
    }
    if (animalsAsync.hasError) {
      return Center(child: Text('Błąd podczas pobierania zwierząt: ${animalsAsync.error}'));
    }

    final rooms = roomsAsync.valueOrNull;
    final kennels = kennelsAsync.valueOrNull;
    final animals = animalsAsync.valueOrNull;

    if (rooms == null || kennels == null || animals == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (rooms.isEmpty) {
      return const Center(child: Text('Brak pomieszczeń w bazie'));
    }

    return _MapBody(rooms: rooms, kennels: kennels, animals: animals);
  }
}

class _MapBody extends StatelessWidget {
  final List<Room> rooms;
  final List<Kennel> kennels;
  final List<Animal> animals;

  const _MapBody({
    required this.rooms,
    required this.kennels,
    required this.animals,
  });

  @override
  Widget build(BuildContext context) {
    final byKennel = groupAnimalsByKennel(animals);
    final totalPlaces = kennels.fold<int>(0, (sum, k) => sum + k.capacity);
    final usedPlaces = kennels.fold<int>(
      0,
          (sum, k) => sum + (byKennel[k.id]?.length ?? 0),
    );
    final repairCount =
        kennels.where((k) => k.technicalStatus == 'needs_repair').length;
    final unassigned = kennels.where((k) => k.roomId == null).toList();

    final rows = rooms.map((r) => r.mapRow + r.rowSpan).reduce(math.max);
    final cols = rooms.map((r) => r.mapCol + r.colSpan).reduce(math.max);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Zajęte miejsca: $usedPlaces/$totalPlaces  ·  Do naprawy: $repairCount',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        StaffPlanFrame(
          child: StaffPlanGrid(
            rows: rows,
            cols: cols,
            maxCellSize: 120,
            cells: rooms.map((room) {
              final roomKennels =
              kennels.where((k) => k.roomId == room.id).toList();
              return StaffPlanCell(
                row: room.mapRow,
                col: room.mapCol,
                rowSpan: room.rowSpan,
                colSpan: room.colSpan,
                child: _RoomTile(
                  room: room,
                  kennels: roomKennels,
                  byKennel: byKennel,
                ),
              );
            }).toList(),
          ),
        ),
        if (unassigned.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              'Boksy bez pomieszczenia: ${unassigned.map((k) => k.number).join(', ')}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _RoomTile extends StatelessWidget {
  final Room room;
  final List<Kennel> kennels;
  final Map<String, List<Animal>> byKennel;

  const _RoomTile({
    required this.room,
    required this.kennels,
    required this.byKennel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = kennels.fold<int>(0, (sum, k) => sum + k.capacity);
    final used =
    kennels.fold<int>(0, (sum, k) => sum + (byKennel[k.id]?.length ?? 0));
    final hasRepair = kennels.any((k) => k.technicalStatus == 'needs_repair');

    final Color tint;
    if (total == 0) {
      tint = Colors.grey;
    } else if (used >= total) {
      tint = kennelFillColor(KennelFill.full);
    } else {
      tint = kennelFillColor(KennelFill.empty);
    }

    return Material(
      color: Color.alphaBlend(tint.withValues(alpha: 0.2), scheme.surface),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: scheme.outline, width: 3),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StaffRoomScreen(room: room),
            ),
          );
        },
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        room.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text('$used/$total miejsc'),
                    ],
                  ),
                ),
              ),
            ),
            if (hasRepair)
              const Positioned(
                top: 4,
                right: 4,
                child: Icon(Icons.build, size: 14, color: Colors.orange),
              ),
          ],
        ),
      ),
    );
  }
}