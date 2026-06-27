import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';

// --- Current User Provider ---
class UserNotifier extends StateNotifier<User> {
  UserNotifier()
      : super(const User(
          id: 'u_1',
          username: 'CyberRunner_99',
          level: 14,
          currentExp: 1450,
          nextLevelExp: 2500,
          avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb', // Mock placeholder logic is implemented, will render beautiful icon avatar fallback
          faction: Faction.blue,
          weeklyHexesClaimed: 12,
          totalDistanceKm: 142.8,
          totalSteps: 185420,
          neutralHexesConquered: 47,
          enemyHexesLiberated: 19,
        ));

  void addWorkoutRewards(double distance, int steps, int hexes) {
    int expGained = (distance * 300 + steps * 0.1 + hexes * 150).toInt();
    int newExp = state.currentExp + expGained;
    int newLevel = state.level;
    int nextExp = state.nextLevelExp;

    // Simple level up logic
    while (newExp >= nextExp) {
      newExp -= nextExp;
      newLevel += 1;
      nextExp = (nextExp * 1.2).toInt();
    }

    state = state.copyWith(
      level: newLevel,
      currentExp: newExp,
      nextLevelExp: nextExp,
      totalDistanceKm: double.parse((state.totalDistanceKm + distance).toStringAsFixed(1)),
      totalSteps: state.totalSteps + steps,
      weeklyHexesClaimed: state.weeklyHexesClaimed + hexes,
      neutralHexesConquered: state.neutralHexesConquered + (hexes ~/ 2) + 1,
      enemyHexesLiberated: state.enemyHexesLiberated + (hexes - (hexes ~/ 2)),
    );
  }

  void addExp(int expGained) {
    int newExp = state.currentExp + expGained;
    int newLevel = state.level;
    int nextExp = state.nextLevelExp;

    while (newExp >= nextExp) {
      newExp -= nextExp;
      newLevel += 1;
      nextExp = (nextExp * 1.2).toInt();
    }

    state = state.copyWith(
      level: newLevel,
      currentExp: newExp,
      nextLevelExp: nextExp,
    );
  }

  void updateUsername(String newName) {
    if (newName.trim().isNotEmpty) {
      state = state.copyWith(username: newName.trim());
    }
  }

  void updateFaction(Faction newFaction) {
    state = state.copyWith(faction: newFaction);
  }

  void resetStats() {
    state = const User(
      id: 'u_1',
      username: 'CyberRunner_99',
      level: 1,
      currentExp: 0,
      nextLevelExp: 1000,
      avatarUrl: '',
      faction: Faction.blue,
      weeklyHexesClaimed: 0,
      totalDistanceKm: 0.0,
      totalSteps: 0,
      neutralHexesConquered: 0,
      enemyHexesLiberated: 0,
    );
  }
}

final userProvider = StateNotifierProvider<UserNotifier, User>((ref) {
  return UserNotifier();
});

// --- Territory Hexes Provider ---
class TerritoryHexesNotifier extends StateNotifier<List<TerritoryHex>> {
  TerritoryHexesNotifier() : super(_initialHexes());

  static List<TerritoryHex> _initialHexes() {
    final List<TerritoryHex> hexes = [];
    final random = Random();
    int idCounter = 1;

    // Generate axial hex grid of radius 3 (-3 to 3)
    for (int q = -3; q <= 3; q++) {
      int r1 = max(-3, -q - 3);
      int r2 = min(3, -q + 3);
      for (int r = r1; r <= r2; r++) {
        // Assign initial factions: random mix of blue, pink, and neutral
        final val = random.nextDouble();
        Faction owner = Faction.neutral;
        if (val < 0.35) {
          owner = Faction.blue;
        } else if (val < 0.70) {
          owner = Faction.pink;
        }
        
        double defense = owner == Faction.neutral ? 0.0 : 0.2 + random.nextDouble() * 0.8;
        
        String name = 'Sector $q-$r';
        if (q == 0 && r == 0) name = 'Sector Core (Faisalabad Central)';
        else if (q == 1 && r == -1) name = 'Canal Road Crossing';
        else if (q == -1 && r == 2) name = 'D-Ground Park';
        else if (q == 2 && r == -2) name = 'Clock Tower Plaza';

        hexes.add(TerritoryHex(
          id: 'hex_$idCounter',
          q: q,
          r: r,
          name: name,
          ownerFaction: owner,
          defenseLevel: double.parse(defense.toStringAsFixed(2)),
        ));
        idCounter++;
      }
    }
    return hexes;
  }

  void claimHex(String hexId, Faction faction) {
    state = [
      for (final hex in state)
        if (hex.id == hexId)
          hex.copyWith(
            ownerFaction: faction,
            defenseLevel: 1.0, // newly claimed is fully fortified
          )
        else
          hex
    ];
  }
  
  void claimHexAtCoordinates(int q, int r, Faction faction) {
    state = [
      for (final hex in state)
        if (hex.q == q && hex.r == r)
          hex.copyWith(
            ownerFaction: faction,
            defenseLevel: 1.0,
          )
        else
          hex
    ];
  }
}

final territoryHexesProvider = StateNotifierProvider<TerritoryHexesNotifier, List<TerritoryHex>>((ref) {
  return TerritoryHexesNotifier();
});

// --- Active Workout State Provider ---
class ActiveWorkoutNotifier extends StateNotifier<ActivitySession> {
  final Ref _ref;
  Timer? _timer;
  final Random _random = Random();
  int _secondsElapsed = 0;

  ActiveWorkoutNotifier(this._ref)
      : super(const ActivitySession(
          isTracking: false,
          distanceKm: 0.0,
          steps: 0,
          activeSeconds: 0,
          hexesClaimed: 0,
          pathPoints: [],
        ));

  void startScouting() {
    _secondsElapsed = 0;
    
    // Initial user path start point on the local canvas map (near center)
    final startPoint = Offset(
      (_random.nextDouble() - 0.5) * 50,
      (_random.nextDouble() - 0.5) * 50,
    );

    state = ActivitySession(
      isTracking: true,
      distanceKm: 0.0,
      steps: 0,
      activeSeconds: 0,
      hexesClaimed: 0,
      pathPoints: [startPoint],
    );

    // Periodically update workout stats
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsElapsed++;
      
      // Simulate fitness progress
      final newDistance = state.distanceKm + 0.0025 + _random.nextDouble() * 0.0015; // ~3-4 meters/sec
      final newSteps = state.steps + 2 + _random.nextInt(3); // 2-4 steps/sec
      
      // Calculate a moving path point
      final lastPoint = state.pathPoints.last;
      final nextPoint = Offset(
        lastPoint.dx + (_random.nextDouble() - 0.5) * 15,
        lastPoint.dy + (_random.nextDouble() - 0.5) * 15,
      );

      final updatedPoints = List<Offset>.from(state.pathPoints)..add(nextPoint);
      
      // Periodically claim a hex (e.g. every 15 seconds)
      int additionalHexes = 0;
      if (_secondsElapsed % 15 == 0) {
        additionalHexes = 1;
        
        // Find a hex to claim in the neighborhood
        final hexes = _ref.read(territoryHexesProvider);
        final neutralOrEnemyHexes = hexes.where((h) => h.ownerFaction != Faction.blue).toList();
        if (neutralOrEnemyHexes.isNotEmpty) {
          final targetHex = neutralOrEnemyHexes[_random.nextInt(neutralOrEnemyHexes.length)];
          _ref.read(territoryHexesProvider.notifier).claimHex(targetHex.id, Faction.blue);
        }
      }

      state = state.copyWith(
        distanceKm: double.parse(newDistance.toStringAsFixed(3)),
        steps: newSteps,
        activeSeconds: _secondsElapsed,
        hexesClaimed: state.hexesClaimed + additionalHexes,
        pathPoints: updatedPoints,
      );
    });
  }

  void stopAndClaim() {
    _timer?.cancel();
    _timer = null;
    
    // Save workout details
    final double finalDistance = state.distanceKm;
    final int finalSteps = state.steps;
    final int finalHexes = state.hexesClaimed;

    // Dispatch rewards to current user progress
    _ref.read(userProvider.notifier).addWorkoutRewards(finalDistance, finalSteps, finalHexes);

    // Reset tracking state
    state = state.copyWith(isTracking: false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final activeWorkoutProvider = StateNotifierProvider<ActiveWorkoutNotifier, ActivitySession>((ref) {
  return ActiveWorkoutNotifier(ref);
});

// --- Chat Room Provider ---
class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  ChatNotifier() : super(_initialMessages());

  static List<ChatMessage> _initialMessages() {
    return [
      ChatMessage(
        id: 'msg_1',
        username: 'NeoGlitch',
        message: 'Pink faction is grouping up near Canal Road. We need defense posts!',
        timestamp: DateTime.now().subtract(const Duration(minutes: 18)),
        faction: Faction.pink,
      ),
      ChatMessage(
        id: 'msg_2',
        username: 'LaserSprint',
        message: 'Just claimed Faisalabad Central clock tower. Fortifying now, let\'s hold it!',
        timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
        faction: Faction.blue,
      ),
      ChatMessage(
        id: 'msg_3',
        username: 'ByteStrider',
        message: 'Nice run Laser! I am heading out for a 5km run in 10 mins to capture the neutral zones in Sector 2.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        faction: Faction.blue,
      ),
      ChatMessage(
        id: 'msg_4',
        username: 'VixenCore',
        message: 'Blue faction controls too much grid territory here. Neutral players, rise up!',
        timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
        faction: Faction.pink,
      ),
    ];
  }

  void sendMessage(String messageText, String username, Faction faction) {
    if (messageText.trim().isEmpty) return;
    
    final newMessage = ChatMessage(
      id: 'msg_${state.length + 1}',
      username: username,
      message: messageText,
      timestamp: DateTime.now(),
      faction: faction,
    );
    state = [...state, newMessage];
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
  return ChatNotifier();
});

// --- Meetups Provider ---
class MeetupNotifier extends StateNotifier<List<MeetupEvent>> {
  MeetupNotifier() : super(_initialMeetups());

  static List<MeetupEvent> _initialMeetups() {
    return [
      MeetupEvent(
        id: 'm_1',
        title: 'Faisalabad Central Dawn Raid',
        host: 'LaserSprint',
        dateTime: DateTime.now().add(const Duration(hours: 14)),
        attendeesCount: 24,
        isJoined: false,
        distanceKm: 4.5,
      ),
      MeetupEvent(
        id: 'm_2',
        title: 'Cyber Hex Defense Sprint',
        host: 'NeoGlitch',
        dateTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
        attendeesCount: 16,
        isJoined: true,
        distanceKm: 6.0,
      ),
      MeetupEvent(
        id: 'm_3',
        title: 'D-Ground Social Jog & Claim',
        host: 'HexByte',
        dateTime: DateTime.now().add(const Duration(days: 2, hours: 5)),
        attendeesCount: 8,
        isJoined: false,
        distanceKm: 3.2,
      ),
    ];
  }

  void toggleJoin(String meetupId) {
    state = [
      for (final event in state)
        if (event.id == meetupId)
          event.copyWith(
            isJoined: !event.isJoined,
            attendeesCount: event.isJoined ? event.attendeesCount - 1 : event.attendeesCount + 1,
          )
        else
          event
    ];
  }
}

final meetupProvider = StateNotifierProvider<MeetupNotifier, List<MeetupEvent>>((ref) {
  return MeetupNotifier();
});

// --- Badges Provider ---
final badgesProvider = Provider<List<VirtualBadge>>((ref) {
  return const [
    VirtualBadge(
      id: 'badge_1',
      title: 'Hex Overlord',
      description: 'Conquer and fortify 15 different neighborhood sectors.',
      icon: Icons.grid_view_rounded,
      isUnlocked: true,
      unlockCriteria: 'Conquer 15 hexes.',
    ),
    VirtualBadge(
      id: 'badge_2',
      title: 'Light Speed',
      description: 'Log a running speed faster than 4:30 min/km.',
      icon: Icons.bolt_rounded,
      isUnlocked: true,
      unlockCriteria: 'Pace under 4:30/km.',
    ),
    VirtualBadge(
      id: 'badge_3',
      title: 'Dawn Patrol',
      description: 'Start scouting before 6:00 AM on three weekdays.',
      icon: Icons.wb_sunny_rounded,
      isUnlocked: true,
      unlockCriteria: '3 early morning runs.',
    ),
    VirtualBadge(
      id: 'badge_4',
      title: 'Fortress builder',
      description: 'Upgrade any neighborhood hex to Level 10 defense.',
      icon: Icons.shield_rounded,
      isUnlocked: false,
      unlockCriteria: 'Raise hex to defense level 10.',
    ),
    VirtualBadge(
      id: 'badge_5',
      title: 'Sector Cleaner',
      description: 'Liberate 5 enemy faction sectors in a single workout.',
      icon: Icons.local_fire_department_rounded,
      isUnlocked: false,
      unlockCriteria: 'Liberate 5 hexes in one run.',
    ),
    VirtualBadge(
      id: 'badge_6',
      title: 'Apex Runner',
      description: 'Reach Level 20 Scout rank.',
      icon: Icons.workspace_premium_rounded,
      isUnlocked: false,
      unlockCriteria: 'Reach level 20.',
    ),
  ];
});

// --- Friends List Provider ---
class FriendsNotifier extends StateNotifier<List<String>> {
  FriendsNotifier() : super(const ['VixenCore', 'ByteStrider']);

  void toggleFriend(String name) {
    if (state.contains(name)) {
      state = state.where((n) => n != name).toList();
    } else {
      state = [...state, name];
    }
  }
}

final friendsProvider = StateNotifierProvider<FriendsNotifier, List<String>>((ref) {
  return FriendsNotifier();
});
