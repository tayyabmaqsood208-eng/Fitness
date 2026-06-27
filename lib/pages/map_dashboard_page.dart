import 'dart:math' as math;
import 'dart:ui';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import 'package:google_fonts/google_fonts.dart';

class MapDashboardPage extends ConsumerStatefulWidget {
  const MapDashboardPage({super.key});

  @override
  ConsumerState<MapDashboardPage> createState() => _MapDashboardPageState();
}

class _MapDashboardPageState extends ConsumerState<MapDashboardPage> with SingleTickerProviderStateMixin {
  // Map Centers & State
  static const LatLng _initialCenter = LatLng(31.4504, 73.1350);
  GoogleMapController? _mapController;

  // Custom Painter Offset State (Desktop fallback only)
  Offset _mapOffset = Offset.zero;
  Offset _dragStart = Offset.zero;
  final double _hexSize = 45.0;

  TerritoryHex? _selectedHex;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  // Detect support for native maps views
  bool get _isGoogleMapSupported {
    if (kIsWeb) return false;
    try {
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        return false;
      }
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      return false;
    }
  }

  void _recenterMap() {
    if (_isGoogleMapSupported && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          const CameraPosition(
            target: _initialCenter,
            zoom: 14.5,
          ),
        ),
      );
    } else {
      setState(() {
        _mapOffset = Offset.zero;
      });
    }
  }

  // --- Real-world LatLng Hexagon Mesh Math Helpers ---

  LatLng _getHexCenterLatLng(int q, int r) {
    const double mapLat = 31.4504;
    const double mapLng = 73.1350;
    const double hexRadius = 0.0016; // approx 170 meters radius
    final double latSpacing = 1.5 * hexRadius;
    final double lngSpacing = math.sqrt(3) * (hexRadius / math.cos(mapLat * math.pi / 180));

    double lat = mapLat + (r + q * 0.5) * latSpacing;
    double lng = mapLng + q * lngSpacing * 0.866; // 0.866 is cos(pi/6)
    return LatLng(lat, lng);
  }

  List<LatLng> _getHexPointsLatLng(LatLng center) {
    const double hexRadius = 0.0016;
    final double latRad = center.latitude * math.pi / 180;
    final double lngRadius = hexRadius / math.cos(latRad);
    final List<LatLng> points = [];

    for (int i = 0; i < 6; i++) {
      double angle = 2.0 * math.pi / 6 * i - math.pi / 6; // pointy-topped vertices
      double lat = center.latitude + hexRadius * math.sin(angle);
      double lng = center.longitude + lngRadius * math.cos(angle);
      points.add(LatLng(lat, lng));
    }
    return points;
  }

  LatLng _offsetToLatLng(Offset offset) {
    const double mapLat = 31.4504;
    const double mapLng = 73.1350;
    // Map simulated coordinate scale to real LatLng offsets
    double lat = mapLat + offset.dy * 0.0001;
    double lng = mapLng + offset.dx * 0.0001;
    return LatLng(lat, lng);
  }

  // Build Google Map Polygons representing active zones
  Set<Polygon> _buildGoogleMapPolygons(List<TerritoryHex> hexes) {
    final Set<Polygon> polygons = {};
    for (final hex in hexes) {
      final isSelected = _selectedHex?.id == hex.id;
      final factionColor = hex.ownerFaction.color;
      final center = _getHexCenterLatLng(hex.q, hex.r);
      final points = _getHexPointsLatLng(center);

      polygons.add(
         Polygon(
           polygonId: PolygonId(hex.id),
           points: points,
           strokeWidth: isSelected ? 3 : 2,
           strokeColor: factionColor,
           fillColor: factionColor.withOpacity(isSelected ? 0.45 : 0.15),
           consumeTapEvents: true,
           onTap: () {
             setState(() {
               _selectedHex = hex;
             });
           },
         ),
      );
    }
    return polygons;
  }

  // Build Google Map Polylines representing workout paths
  Set<Polyline> _buildGoogleMapPolylines(List<Offset> pathPoints) {
    if (pathPoints.isEmpty) return {};
    final List<LatLng> points = [];
    for (final offset in pathPoints) {
      points.add(_offsetToLatLng(offset));
    }
    return {
      Polyline(
        polylineId: const PolylineId('scouting_workout_path'),
        points: points,
        color: CyberTheme.neonGreen,
        width: 5,
        jointType: JointType.round,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final hexes = ref.watch(territoryHexesProvider);
    final workout = ref.watch(activeWorkoutProvider);
    final user = ref.watch(userProvider);

    // Calculate Faction percentages
    final blueHexes = hexes.where((h) => h.ownerFaction == Faction.blue).length;
    final pinkHexes = hexes.where((h) => h.ownerFaction == Faction.pink).length;
    final totalOwned = blueHexes + pinkHexes;
    final bluePercent = totalOwned > 0 ? (blueHexes / totalOwned * 100).toInt() : 50;

    return Scaffold(
      backgroundColor: CyberTheme.background,
      body: Stack(
        children: [
          // 1. Google Map or Fallback CustomPaint Canvas
          if (_isGoogleMapSupported)
            GoogleMap(
              onMapCreated: (controller) {
                _mapController = controller;
              },
              initialCameraPosition: const CameraPosition(
                target: _initialCenter,
                zoom: 14.5,
              ),
              polygons: _buildGoogleMapPolygons(hexes),
              polylines: _buildGoogleMapPolylines(workout.pathPoints),
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              compassEnabled: false,
            )
          else
            GestureDetector(
              onPanStart: (details) {
                _dragStart = details.localPosition - _mapOffset;
              },
              onPanUpdate: (details) {
                setState(() {
                  _mapOffset = details.localPosition - _dragStart;
                });
              },
              onTapDown: (details) {
                final size = MediaQuery.of(context).size;
                final hex = _findHexAt(details.localPosition, _mapOffset, _hexSize, hexes, size);
                setState(() {
                  _selectedHex = hex;
                });
              },
              child: CustomPaint(
                size: Size.infinite,
                painter: HexGridPainter(
                  hexes: hexes,
                  hexSize: _hexSize,
                  mapOffset: _mapOffset,
                  selectedHex: _selectedHex,
                  workoutPath: workout.isTracking ? workout.pathPoints : const [],
                  pulseValue: _pulseController.value,
                ),
              ),
            ),

          // 2. Neon Radar Grid overlay (visible in custom canvas only)
          if (!_isGoogleMapSupported)
            IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.2,
                    colors: [
                      Colors.transparent,
                      CyberTheme.background.withOpacity(0.4),
                      CyberTheme.background,
                    ],
                  ),
                ),
              ),
            ),

          // 3. UI overlays (normal dashboard hud vs active workout screens)
          if (!workout.isTracking) ...[
            _buildTopStatusBar(user, bluePercent),
            _buildRecenterButton(),
            _buildStartScoutingButton(workout),
            if (_selectedHex != null) _buildSelectedHexCard(_selectedHex!),
          ] else ...[
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0),
                child: Container(
                  color: Colors.white.withOpacity(0.75),
                ),
              ),
            ),
            _buildWorkoutHUD(workout),
            _buildStopScoutingButton(workout),
          ],
        ],
      ),
    );
  }

  // --- Normal Mode Widgets ---

  Widget _buildTopStatusBar(User user, int bluePercent) {
    return Positioned(
      top: 60,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: CyberTheme.glassmorphic(borderRadius: 16),
        child: Row(
          children: [
            // Level Badge
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: CyberTheme.neonBlue, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: CyberTheme.neonBlue.withOpacity(0.4),
                    blurRadius: 8,
                  )
                ],
                gradient: const LinearGradient(
                  colors: [CyberTheme.surface, CyberTheme.surfaceLighter],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Text(
                  '${user.level}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: CyberTheme.neonBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Dominance Text and Bar
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sector 4-B Faisalabad Central',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: SizedBox(
                            height: 6,
                            child: LinearProgressIndicator(
                              value: bluePercent / 100,
                              backgroundColor: CyberTheme.neonPink,
                              valueColor: const AlwaysStoppedAnimation<Color>(CyberTheme.neonBlue),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$bluePercent% Blue',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: CyberTheme.neonBlue,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecenterButton() {
    return Positioned(
      bottom: 24,
      left: 24,
      child: FloatingActionButton(
        onPressed: _recenterMap,
        backgroundColor: CyberTheme.neonBlue,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(Icons.gps_fixed, color: Colors.white),
      ),
    );
  }

  Widget _buildStartScoutingButton(ActivitySession workout) {
    return Positioned(
      bottom: 24,
      right: 24,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: CyberTheme.neonGreen.withOpacity(0.3 * _pulseController.value),
                  blurRadius: 15,
                  spreadRadius: 3,
                )
              ],
            ),
            child: child,
          );
        },
        child: FloatingActionButton.extended(
          onPressed: () {
            ref.read(activeWorkoutProvider.notifier).startScouting();
            setState(() {
              _selectedHex = null; // dismiss popup
            });
          },
          backgroundColor: CyberTheme.neonGreen,
          foregroundColor: Colors.white,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          icon: const Icon(Icons.directions_run, color: Colors.white),
          label: Text(
            'START SCOUTING',
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedHexCard(TerritoryHex hex) {
    final factionColor = hex.ownerFaction.color;

    return Positioned(
      bottom: 90,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: CyberTheme.cyberpunkCard(borderColor: factionColor, borderRadius: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    hex.name,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: CyberTheme.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18, color: CyberTheme.textSecondary),
                  onPressed: () => setState(() => _selectedHex = null),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'COORDINATES: (${hex.q}, ${hex.r})',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
            ),
            const Divider(height: 20, color: Colors.black12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('OWNING FACTION', style: TextStyle(fontSize: 9, color: CyberTheme.textSecondary)),
                    const SizedBox(height: 2),
                    Text(
                      hex.ownerFaction.nameString.toUpperCase(),
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: factionColor,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('DEFENSE RATING', style: TextStyle(fontSize: 9, color: CyberTheme.textSecondary)),
                    const SizedBox(height: 2),
                    Text(
                      '${(hex.defenseLevel * 100).toInt()}% SECURE',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: factionColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- Active Workout Mode HUD overlay ---

  Widget _buildWorkoutHUD(ActivitySession workout) {
    final minutes = (workout.activeSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (workout.activeSeconds % 60).toString().padLeft(2, '0');

    return Positioned(
      top: 60,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: CyberTheme.cyberpunkCard(
          borderColor: CyberTheme.neonGreen.withOpacity(0.5),
          borderRadius: 20,
          glow: true,
          glowColor: CyberTheme.neonGreen.withOpacity(0.1),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SCOUTING WORKOUT ACTIVE',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: CyberTheme.neonGreen,
                    letterSpacing: 1.0,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: CyberTheme.neonRed,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'LIVE SYNC',
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: CyberTheme.neonRed,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildWorkoutStatCard('DISTANCE', '${workout.distanceKm}', 'KM'),
                _buildWorkoutStatCard('STEPS LOGGED', '${workout.steps}', 'STEPS'),
                _buildWorkoutStatCard('TIME ELAPSED', '$minutes:$seconds', 'MIN'),
              ],
            ),
            const Divider(height: 24, color: Colors.black12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.grid_view_rounded, color: CyberTheme.neonBlue, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Sectors captured this run:',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
                Text(
                  '+${workout.hexesClaimed}',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: CyberTheme.neonBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutStatCard(String label, String value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 8,
                fontWeight: FontWeight.bold,
                color: CyberTheme.textSecondary,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: CyberTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          unit,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 8),
        ),
      ],
    );
  }

  Widget _buildStopScoutingButton(ActivitySession workout) {
    return Positioned(
      bottom: 30,
      left: 32,
      right: 32,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: CyberTheme.neonRed.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () {
            ref.read(activeWorkoutProvider.notifier).stopAndClaim();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: CyberTheme.surface,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                  borderRadius: BorderRadius.circular(8),
                ),
                content: Text(
                  'Scouting completed! Logged +${workout.hexesClaimed} sectors, gained rewards.',
                  style: GoogleFonts.outfit(color: CyberTheme.textPrimary),
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: CyberTheme.neonRed,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.stop_rounded),
          label: Text(
            'COMPLETE SCOUTING SESSION',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  // --- Fallback Canvas coordinate tap helper ---

  TerritoryHex? _findHexAt(Offset localPosition, Offset offset, double size, List<TerritoryHex> hexes, Size widgetSize) {
    // Converts pixel coordinates on the custom canvas to q,r coordinates
    final centerOffset = Offset(widgetSize.width / 2, widgetSize.height / 2) + offset;
    final relativePoint = localPosition - centerOffset;

    // Estimate layout
    double bestDist = double.infinity;
    TerritoryHex? bestHex;

    for (final hex in hexes) {
      final double hexRadius = size;
      final double latSpacing = 1.5 * hexRadius;
      final double lngSpacing = math.sqrt(3) * hexRadius;

      // Local layout coords
      final double x = hex.q * lngSpacing + hex.r * lngSpacing * 0.5;
      final double y = hex.r * latSpacing;
      final hexCenter = Offset(x, y);

      final double dist = (relativePoint - hexCenter).distance;
      if (dist < hexRadius && dist < bestDist) {
        bestDist = dist;
        bestHex = hex;
      }
    }
    return bestHex;
  }
}

// --- Fallback Custom Paint Grid Painter ---

class HexGridPainter extends CustomPainter {
  final List<TerritoryHex> hexes;
  final double hexSize;
  final Offset mapOffset;
  final TerritoryHex? selectedHex;
  final List<Offset> workoutPath;
  final double pulseValue;

  HexGridPainter({
    required this.hexes,
    required this.hexSize,
    required this.mapOffset,
    required this.selectedHex,
    required this.workoutPath,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    // Recenter map center point
    final centerOffset = Offset(size.width / 2, size.height / 2) + mapOffset;
    canvas.translate(centerOffset.dx, centerOffset.dy);

    // 1. Paint Hexagon Sectors
    for (final hex in hexes) {
      final isSelected = selectedHex?.id == hex.id;
      final double latSpacing = 1.5 * hexSize;
      final double lngSpacing = math.sqrt(3) * hexSize;

      // Coordinate positions
      final double x = hex.q * lngSpacing + hex.r * lngSpacing * 0.5;
      final double y = hex.r * latSpacing;

      _paintHex(canvas, Offset(x, y), hex, isSelected);
    }

    // 2. Paint Workout GPS Path (if active)
    if (workoutPath.isNotEmpty) {
      final pathPaint = Paint()
        ..color = CyberTheme.neonGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..imageFilter = ImageFilter.blur(sigmaX: 1.0, sigmaY: 1.0);

      final path = Path();
      path.moveTo(workoutPath.first.dx, workoutPath.first.dy);
      for (int i = 1; i < workoutPath.length; i++) {
        path.lineTo(workoutPath[i].dx, workoutPath[i].dy);
      }
      canvas.drawPath(path, pathPaint);

      // Pulse indicator
      final pulsePaint = Paint()
        ..color = CyberTheme.neonGreen
        ..style = PaintingStyle.fill;
      
      final glowPaint = Paint()
        ..color = CyberTheme.neonGreen.withOpacity(1.0 - pulseValue)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(workoutPath.last, 6.0, pulsePaint);
      canvas.drawCircle(workoutPath.last, 6.0 + (pulseValue * 12.0), glowPaint);
    }

    canvas.restore();
  }

  void _paintHex(Canvas canvas, Offset center, TerritoryHex hex, bool isSelected) {
    final path = _getPointyHexPath(center, hexSize - 2);
    final factionColor = hex.ownerFaction.color;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = factionColor.withOpacity(isSelected ? 0.45 : 0.15);
    canvas.drawPath(path, fillPaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 3.0 : 1.2
      ..color = isSelected ? factionColor : factionColor.withOpacity(0.5);
    canvas.drawPath(path, borderPaint);

    // Faction icons in center
    if (hex.ownerFaction == Faction.neutral) {
      final dotPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = CyberTheme.neutral.withOpacity(0.4);
      canvas.drawCircle(center, 4.0, dotPaint);
    } else {
      final shieldPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = factionColor.withOpacity(isSelected ? 0.8 : 0.6);
      final shieldBorderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withOpacity(0.8);
      
      final shieldPath = _getShieldPath(center, 12.0);
      canvas.drawPath(shieldPath, shieldPaint);
      canvas.drawPath(shieldPath, shieldBorderPaint);
    }
  }

  Path _getShieldPath(Offset center, double size) {
    final path = Path();
    double w = size * 0.8;
    double h = size * 1.0;
    path.moveTo(center.dx, center.dy - h / 2);
    path.lineTo(center.dx + w / 2, center.dy - h / 4);
    path.quadraticBezierTo(center.dx + w / 2, center.dy + h / 4, center.dx, center.dy + h / 2);
    path.quadraticBezierTo(center.dx - w / 2, center.dy + h / 4, center.dx - w / 2, center.dy - h / 4);
    path.close();
    return path;
  }

  Path _getPointyHexPath(Offset center, double size) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      double angle = 2.0 * math.pi / 6 * i - math.pi / 6;
      double x = center.dx + size * math.cos(angle);
      double y = center.dy + size * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant HexGridPainter oldDelegate) {
    return oldDelegate.hexes != hexes ||
        oldDelegate.hexSize != hexSize ||
        oldDelegate.mapOffset != mapOffset ||
        oldDelegate.selectedHex != selectedHex ||
        oldDelegate.workoutPath != workoutPath ||
        oldDelegate.pulseValue != pulseValue;
  }
}
