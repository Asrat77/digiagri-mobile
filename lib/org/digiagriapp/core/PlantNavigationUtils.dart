import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'dart:math';

// Helper function to find which row is closest to a plant
FieldRow? findNearestRowToPlant(FieldPlant plant, List<FieldRow> rows) {
  if (rows.isEmpty) return null;

  // Get plant coordinates
  double plantX = plant.geom!.coordinates[0]; // longitude
  double plantY = plant.geom!.coordinates[1]; // latitude

  FieldRow? nearestRow;
  double minDistance = double.infinity;

  for (var row in rows) {
    // Extract coordinates of row polyline
    List rowCoords = row.geom!.coordinates as List;
    double rowMinDistance = double.infinity;

    // Check each segment of the row
    for (int i = 0; i < rowCoords.length - 1; i++) {
      double x1 = rowCoords[i][0]; // longitude
      double y1 = rowCoords[i][1]; // latitude
      double x2 = rowCoords[i + 1][0];
      double y2 = rowCoords[i + 1][1];

      // Calculate distance from point to line segment
      double distance = distanceToLineSegment(plantX, plantY, x1, y1, x2, y2);

      if (distance < rowMinDistance) {
        rowMinDistance = distance;
      }
    }

    if (rowMinDistance < minDistance) {
      minDistance = rowMinDistance;
      nearestRow = row;
    }
  }

  return nearestRow;
}

// Calculate distance from point to line segment
double distanceToLineSegment(
    double px, double py, double x1, double y1, double x2, double y2) {
  final double A = px - x1;
  final double B = py - y1;
  final double C = x2 - x1;
  final double D = y2 - y1;

  final double dot = A * C + B * D;
  final double lenSq = C * C + D * D;
  double param = -1;

  if (lenSq != 0) {
    param = dot / lenSq;
  }

  double xx, yy;

  if (param < 0) {
    xx = x1;
    yy = y1;
  } else if (param > 1) {
    xx = x2;
    yy = y2;
  } else {
    xx = x1 + param * C;
    yy = y1 + param * D;
  }

  final double dx = px - xx;
  final double dy = py - yy;

  return sqrt(dx * dx + dy * dy);
}

int? findAdjacentPlantId(int? currentPlantId, List<FieldPlant> plants,
    List<FieldRow> rows, bool findNext) {
  if (currentPlantId == null || plants.isEmpty || rows.isEmpty) {
    return null;
  }

  // Find the current plant
  FieldPlant? currentPlant;
  try {
    currentPlant = plants.firstWhere((p) => p.id == currentPlantId);
  } catch (e) {
    return null; // Plant not found
  }

  // Find the row that contains the current plant
  FieldRow? plantRow = findNearestRowToPlant(currentPlant, rows);
  if (plantRow == null) {
    return null; // No row found
  }

  // Get all plants that are closest to this row
  List<FieldPlant> plantsInRow = [];
  for (var plant in plants) {
    FieldRow? nearestRow = findNearestRowToPlant(plant, rows);
    if (nearestRow != null && nearestRow.id == plantRow.id) {
      plantsInRow.add(plant);
    }
  }

  if (plantsInRow.length <= 1) {
    return null; // No other plants in this row
  }

  // Calculate position along the row for each plant
  plantsInRow.sort((a, b) {
    // Simple sorting by longitude if the row is mostly east-west oriented
    return a.geom!.coordinates[0].compareTo(b.geom!.coordinates[0]);
  });

  // Find index of current plant in sorted list
  int currentIndex = plantsInRow.indexWhere((p) => p.id == currentPlantId);
  if (currentIndex == -1) return null;

  // Return previous or next plant ID
  if (findNext) {
    if (currentIndex < plantsInRow.length - 1) {
      return plantsInRow[currentIndex + 1].id;
    }
  } else {
    if (currentIndex > 0) {
      return plantsInRow[currentIndex - 1].id;
    }
  }

  return null; // No previous/next plant found
}
