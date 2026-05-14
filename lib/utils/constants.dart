import 'dart:math';

// Game Map Constants
const double MAP_SIZE = 14142.0;
const int PELLET_COUNT = 2000;
const int VIRUS_COUNT = 50;

// Cell Mechanics Constants
const double MIN_SPLIT_MASS = 35.0;
const int MAX_SPLITS = 16;
const double EJECT_MASS = 12.0;
const double EJECT_LOSS = 16.0;
const int BOT_COUNT_OFFLINE = 29;
const int TICK_RATE = 30;

// Split & Eject Physics
const double SPLIT_LAUNCH_SPEED = 730.0;
const double EJECT_LAUNCH_SPEED = 780.0;
const double EJECT_MASS_MIN = 26.0; // Must have > 26 to eject

// Physics & Collision Constants
const double PELLET_RADIUS = 5.0;
const double VIRUS_RADIUS = 100.0;
const double EAT_THRESHOLD = 1.1; // mass >= 1.1x target mass

// Formulas
/// Agar.io speed formula: speed = 2.2 * mass^(-0.439) * 130
double calculateSpeed(double mass) {
  if (mass <= 0) return 0;
  return 2.2 * pow(mass, -0.439) * 130;
}

/// Agar.io merge time formula: mergeTime = 30 + (mass * 0.02) seconds
double calculateMergeTime(double mass) {
  return 30 + (mass * 0.02);
}

/// Area-based mass to radius conversion: radius = sqrt(mass / pi) * 10
double massToRadius(double mass) {
  if (mass <= 0) return 0;
  return sqrt(mass / pi) * 10;
}

/// Radius back to mass conversion: mass = pi * (radius / 10)^2
double radiusToMass(double radius) {
  return pi * pow(radius / 10, 2);
}
