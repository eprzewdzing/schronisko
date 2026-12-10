import 'package:flutter/material.dart';
import 'package:inzynierka/models/animal.dart';
import 'package:inzynierka/models/kennel.dart';

Map<String, List<Animal>> groupAnimalsByKennel(List<Animal> animals) {
  final result = <String, List<Animal>>{};
  for (final animal in animals) {
    final kennelId = animal.kennelId;
    if (kennelId == null) continue;
    result.putIfAbsent(kennelId, () => []).add(animal);
  }
  return result;
}

enum KennelFill { empty, partial, full }

KennelFill kennelFill(Kennel kennel, int occupantCount) {
  if (occupantCount == 0) return KennelFill.empty;
  if (occupantCount >= kennel.capacity) return KennelFill.full;
  return KennelFill.partial;
}

Color kennelFillColor(KennelFill fill) {
  switch (fill) {
    case KennelFill.empty:
      return Colors.green;
    case KennelFill.partial:
      return Colors.amber;
    case KennelFill.full:
      return Colors.blueGrey;
  }
}

List<Animal> assignableAnimals(List<Animal> animals, List<Animal> occupants) {
  final species = occupants.isEmpty ? null : occupants.first.species;
  final result = animals.where((animal) {
    if (animal.kennelId != null) return false;
    if (animal.status == 'adopted') return false;
    if (species != null && animal.species != species) return false;
    return true;
  }).toList();
  result.sort((a, b) => a.name.compareTo(b.name));
  return result;
}