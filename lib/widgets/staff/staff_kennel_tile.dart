import 'package:flutter/material.dart';
import 'package:inzynierka/constants/animal_options.dart';
import 'package:inzynierka/models/animal.dart';
import 'package:inzynierka/models/kennel.dart';
import 'package:inzynierka/utils/kennel_occupancy.dart';

class StaffKennelTile extends StatelessWidget {
  final Kennel kennel;
  final List<Animal> occupants;
  final VoidCallback onTap;

  const StaffKennelTile({
    super.key,
    required this.kennel,
    required this.occupants,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fill = kennelFill(kennel, occupants.length);
    final color = kennelFillColor(fill);
    final needsRepair = kennel.technicalStatus == 'needs_repair';
    final speciesSet = occupants.map((a) => a.species).toSet();
    final isMixed = speciesSet.length > 1;
    final speciesLabel = speciesSet.length == 1
        ? (speciesLabels[speciesSet.first] ?? '')
        : '';

    return Material(
      color: color.withValues(alpha: 0.25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: needsRepair ? Colors.orange : color,
          width: needsRepair ? 3 : 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        kennel.number,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.pets, size: 14),
                          const SizedBox(width: 4),
                          Text('${occupants.length}/${kennel.capacity}'),
                        ],
                      ),
                      if (speciesLabel.isNotEmpty)
                        Text(
                          speciesLabel,
                          style: const TextStyle(fontSize: 11),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (needsRepair)
              const Positioned(
                top: 3,
                right: 3,
                child: Icon(Icons.build, size: 14, color: Colors.orange),
              ),
            if (isMixed)
              const Positioned(
                top: 3,
                left: 3,
                child: Icon(Icons.warning_amber, size: 16, color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }
}

class KennelLegend extends StatelessWidget {
  const KennelLegend({super.key});

  Widget _item(String label, Color color, {bool repair = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.25),
            border: Border.all(color: color, width: repair ? 3 : 1.5),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        _item('Wolny', kennelFillColor(KennelFill.empty)),
        _item('Są miejsca', kennelFillColor(KennelFill.partial)),
        _item('Pełny', kennelFillColor(KennelFill.full)),
        _item('Do naprawy', Colors.orange, repair: true),
      ],
    );
  }
}