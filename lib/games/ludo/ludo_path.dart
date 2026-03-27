import 'dart:math';

/// Represents a cell on the Ludo board.
class LudoCell {
  final int x;
  final int y;
  final bool isSafe;

  const LudoCell(this.x, this.y, {this.isSafe = false});

  @override
  bool operator ==(Object other) =>
      other is LudoCell && other.x == x && other.y == y;

  @override
  int get hashCode => x.hashCode ^ (y.hashCode << 16);

  @override
  String toString() => 'Cell($x,$y)';
}

/// Generates paths for the classic 15×15 Ludo board (2–4 players).
class ClassicLudoPath {
  ClassicLudoPath._();

  /// Safe cell positions on the classic board (star cells + home-column entries).
  static const List<int> safeIndices = [0, 8, 13, 21, 26, 34, 39, 47];

  /// Shared outer path (52 cells), starting from red's exit.
  static final List<LudoCell> outerPath = _buildOuterPath();

  /// Home columns per player index (0=Red, 1=Green, 2=Yellow, 3=Blue).
  /// Each home column has 6 cells leading to the center.
  static final List<List<LudoCell>> homeColumns = [
    // Red: column going right from (1,7) to (6,7)
    [for (int i = 1; i <= 6; i++) LudoCell(i, 7)],
    // Green: column going down from (7,1) to (7,6)
    [for (int i = 1; i <= 6; i++) LudoCell(7, i)],
    // Yellow: column going left from (13,7) to (8,7)
    [for (int i = 13; i >= 8; i--) LudoCell(i, 7)],
    // Blue: column going up from (7,13) to (7,8)
    [for (int i = 13; i >= 8; i--) LudoCell(7, i)],
  ];

  /// Start index on the outer path for each player.
  static const List<int> startIndices = [0, 13, 26, 39];

  /// Home base positions (4 tokens per player).
  static final List<List<LudoCell>> homeBases = [
    // Red: top-left quadrant
    [LudoCell(1, 1), LudoCell(4, 1), LudoCell(1, 4), LudoCell(4, 4)],
    // Green: top-right quadrant
    [LudoCell(10, 1), LudoCell(13, 1), LudoCell(10, 4), LudoCell(13, 4)],
    // Yellow: bottom-right quadrant
    [LudoCell(10, 10), LudoCell(13, 10), LudoCell(10, 13), LudoCell(13, 13)],
    // Blue: bottom-left quadrant
    [LudoCell(1, 10), LudoCell(4, 10), LudoCell(1, 13), LudoCell(4, 13)],
  ];

  static List<LudoCell> _buildOuterPath() {
    // 52 cells around the outer ring. We trace them clockwise starting
    // from the red exit cell (just outside the red home base).
    final path = <LudoCell>[];

    // Segment 1: Red start → top edge (going up then right)
    // Red exit: (1,6) going up
    for (int y = 6; y >= 0; y--) {
      path.add(LudoCell(6, y));
    }
    // Top edge going right
    for (int x = 7; x <= 8; x++) {
      path.add(LudoCell(x, 0));
    }
    // Going down right side
    for (int y = 1; y <= 6; y++) {
      path.add(LudoCell(8, y));
    }
    // Right towards green
    for (int x = 9; x <= 14; x++) {
      path.add(LudoCell(x, 6));
    }
    // Down
    for (int y = 7; y <= 8; y++) {
      path.add(LudoCell(14, y));
    }
    // Left along bottom of green
    for (int x = 13; x >= 8; x--) {
      path.add(LudoCell(x, 8));
    }
    // Down towards yellow
    for (int y = 9; y <= 14; y++) {
      path.add(LudoCell(8, y));
    }
    // Bottom edge going left
    for (int x = 7; x >= 6; x--) {
      path.add(LudoCell(x, 14));
    }
    // Going up left side
    for (int y = 13; y >= 8; y--) {
      path.add(LudoCell(6, y));
    }
    // Left towards blue
    for (int x = 5; x >= 0; x--) {
      path.add(LudoCell(x, 8));
    }
    // Up
    for (int y = 7; y >= 6; y--) {
      path.add(LudoCell(0, y));
    }
    // Right along top of blue back to start
    for (int x = 1; x <= 5; x++) {
      path.add(LudoCell(x, 6));
    }

    return path;
  }

  /// Get the entry index into the outer path where player enters home column.
  /// This is the cell just before their home column entrance.
  static int homeEntryIndex(int playerIndex) {
    // Each player enters home after completing a lap.
    // Red enters home at outer index 51 (the cell just before index 0 wrapping).
    return (startIndices[playerIndex] + 51) % 52;
  }

  /// Build the full path for a player: outer path (rotated) + home column.
  static List<LudoCell> fullPath(int playerIndex) {
    final start = startIndices[playerIndex];
    final path = <LudoCell>[];
    // Walk the outer ring from this player's start
    for (int i = 0; i < 51; i++) {
      path.add(outerPath[(start + i) % 52]);
    }
    // Then the home column (6 cells)
    path.addAll(homeColumns[playerIndex]);
    // Total: 57 cells. Index 56 = final home.
    return path;
  }

  /// Get target cell after moving [steps] from [currentPathIndex].
  /// Returns null if move would overshoot the final home cell.
  static int? getNextIndex(int currentPathIndex, int steps, int playerIndex) {
    final maxIndex = 56; // 51 outer + 6 home - 1
    final target = currentPathIndex + steps;
    if (target > maxIndex) return null; // overshoot
    return target;
  }
}

/// Generates paths for extended boards (5–15 players).
class ExtendedLudoPath {
  final int playerCount;
  late final int segmentLength; // cells per segment between adjacent home entries
  late final int outerPathLength;
  late final int homeColumnLength;
  late final List<LudoCell> outerPath;
  late final List<List<LudoCell>> homeColumns;
  late final List<int> startIndices;
  late final List<List<LudoCell>> homeBases;
  late final List<int> safeIndices;

  ExtendedLudoPath(this.playerCount) {
    segmentLength = 10; // cells between each player's section
    outerPathLength = playerCount * segmentLength;
    homeColumnLength = 5;

    outerPath = _buildCircularOuterPath();
    homeColumns = _buildHomeColumns();
    startIndices = List.generate(playerCount, (i) => i * segmentLength);
    homeBases = _buildHomeBases();
    safeIndices = _buildSafeIndices();
  }

  List<LudoCell> _buildCircularOuterPath() {
    // Arrange cells in a circle.
    final cells = <LudoCell>[];
    final radius = 160.0; // logical radius
    final center = 200.0; // logical center
    for (int i = 0; i < outerPathLength; i++) {
      final angle = (2 * pi * i / outerPathLength) - pi / 2;
      final x = (center + radius * cos(angle)).round();
      final y = (center + radius * sin(angle)).round();
      cells.add(LudoCell(x, y));
    }
    return cells;
  }

  List<List<LudoCell>> _buildHomeColumns() {
    // Each player's home column leads from the outer ring inward.
    final columns = <List<LudoCell>>[];
    final centerX = 200.0;
    final centerY = 200.0;
    final radius = 160.0;
    for (int p = 0; p < playerCount; p++) {
      final angle = (2 * pi * p / playerCount) - pi / 2;
      final col = <LudoCell>[];
      for (int step = 1; step <= homeColumnLength; step++) {
        final r = radius - (step * radius / (homeColumnLength + 1));
        final x = (centerX + r * cos(angle)).round();
        final y = (centerY + r * sin(angle)).round();
        col.add(LudoCell(x, y));
      }
      columns.add(col);
    }
    return columns;
  }

  List<List<LudoCell>> _buildHomeBases() {
    // 4 tokens per player, positioned outside the ring near their start.
    final bases = <List<LudoCell>>[];
    final centerX = 200.0;
    final centerY = 200.0;
    final outerRadius = 200.0;
    for (int p = 0; p < playerCount; p++) {
      final angle = (2 * pi * p / playerCount) - pi / 2;
      final base = <LudoCell>[];
      for (int t = 0; t < 4; t++) {
        final offset = (t - 1.5) * 12.0;
        final perpAngle = angle + pi / 2;
        final x = (centerX + outerRadius * cos(angle) + offset * cos(perpAngle)).round();
        final y = (centerY + outerRadius * sin(angle) + offset * sin(perpAngle)).round();
        base.add(LudoCell(x, y));
      }
      bases.add(base);
    }
    return bases;
  }

  List<int> _buildSafeIndices() {
    // First cell of each segment + midpoint are safe.
    final safes = <int>[];
    for (int p = 0; p < playerCount; p++) {
      safes.add(p * segmentLength);
      safes.add(p * segmentLength + segmentLength ~/ 2);
    }
    return safes;
  }

  List<LudoCell> fullPath(int playerIndex) {
    final start = startIndices[playerIndex];
    final path = <LudoCell>[];
    for (int i = 0; i < outerPathLength - 1; i++) {
      path.add(outerPath[(start + i) % outerPathLength]);
    }
    path.addAll(homeColumns[playerIndex]);
    return path;
  }

  int get maxPathIndex => outerPathLength - 2 + homeColumnLength;

  int? getNextIndex(int currentPathIndex, int steps, int playerIndex) {
    final target = currentPathIndex + steps;
    if (target > maxPathIndex) return null;
    return target;
  }
}
