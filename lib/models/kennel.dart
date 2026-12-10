class Kennel {
  final String id;
  final String number;
  final String technicalStatus;
  final String? roomId;
  final int? gridRow;
  final int? gridCol;
  final int capacity;

  Kennel({
    required this.id,
    required this.number,
    required this.technicalStatus,
    this.roomId,
    this.gridRow,
    this.gridCol,
    this.capacity = 1,
  });

  factory Kennel.fromJson(Map<String, dynamic> json) {
    return Kennel(
      id: json['id'] as String,
      number: json['number'] as String,
      technicalStatus: json['technical_status'] as String,
      roomId: json['room_id'] as String?,
      gridRow: json['grid_row'] as int?,
      gridCol: json['grid_col'] as int?,
      capacity: (json['capacity'] as int?) ?? 1,
    );
  }

  Kennel copyWith({String? technicalStatus}) {
    return Kennel(
      id: id,
      number: number,
      technicalStatus: technicalStatus ?? this.technicalStatus,
      roomId: roomId,
      gridRow: gridRow,
      gridCol: gridCol,
      capacity: capacity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'technical_status': technicalStatus,
      'room_id': roomId,
      'grid_row': gridRow,
      'grid_col': gridCol,
      'capacity': capacity,
    };
  }
}