class Room {
  final String id;
  final String name;
  final int mapRow;
  final int mapCol;
  final int rowSpan;
  final int colSpan;

  Room({
    required this.id,
    required this.name,
    required this.mapRow,
    required this.mapCol,
    this.rowSpan = 1,
    this.colSpan = 1,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] as String,
      name: json['name'] as String,
      mapRow: json['map_row'] as int,
      mapCol: json['map_col'] as int,
      rowSpan: json['row_span'] as int,
      colSpan: json['col_span'] as int,
    );
  }
}