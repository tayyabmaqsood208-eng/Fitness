import 'package:flutter/material.dart';

enum Faction {
  blue, // Faction A
  pink, // Faction B
  neutral
}

extension FactionExtension on Faction {
  String get nameString {
    switch (this) {
      case Faction.blue:
        return 'Blue Faction';
      case Faction.pink:
        return 'Orange Faction';
      case Faction.neutral:
        return 'Neutral';
    }
  }

  Color get color {
    switch (this) {
      case Faction.blue:
        return const Color(0xFF2563EB);
      case Faction.pink:
        return const Color(0xFFEA580C);
      case Faction.neutral:
        return const Color(0xFF64748B);
    }
  }
}

class User {
  final String id;
  final String username;
  final int level;
  final int currentExp;
  final int nextLevelExp;
  final String avatarUrl;
  final Faction faction;
  final int weeklyHexesClaimed;
  final double totalDistanceKm;
  final int totalSteps;
  final int neutralHexesConquered;
  final int enemyHexesLiberated;

  const User({
    required this.id,
    required this.username,
    required this.level,
    required this.currentExp,
    required this.nextLevelExp,
    required this.avatarUrl,
    required this.faction,
    required this.weeklyHexesClaimed,
    required this.totalDistanceKm,
    required this.totalSteps,
    required this.neutralHexesConquered,
    required this.enemyHexesLiberated,
  });

  User copyWith({
    String? id,
    String? username,
    int? level,
    int? currentExp,
    int? nextLevelExp,
    String? avatarUrl,
    Faction? faction,
    int? weeklyHexesClaimed,
    double? totalDistanceKm,
    int? totalSteps,
    int? neutralHexesConquered,
    int? enemyHexesLiberated,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      level: level ?? this.level,
      currentExp: currentExp ?? this.currentExp,
      nextLevelExp: nextLevelExp ?? this.nextLevelExp,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      faction: faction ?? this.faction,
      weeklyHexesClaimed: weeklyHexesClaimed ?? this.weeklyHexesClaimed,
      totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
      totalSteps: totalSteps ?? this.totalSteps,
      neutralHexesConquered: neutralHexesConquered ?? this.neutralHexesConquered,
      enemyHexesLiberated: enemyHexesLiberated ?? this.enemyHexesLiberated,
    );
  }
}

class TerritoryHex {
  final String id;
  final int q; // Axial coordinate Q
  final int r; // Axial coordinate R
  final String name;
  final Faction ownerFaction;
  final double defenseLevel; // 0.0 to 1.0

  const TerritoryHex({
    required this.id,
    required this.q,
    required this.r,
    required this.name,
    required this.ownerFaction,
    required this.defenseLevel,
  });

  TerritoryHex copyWith({
    String? id,
    int? q,
    int? r,
    String? name,
    Faction? ownerFaction,
    double? defenseLevel,
  }) {
    return TerritoryHex(
      id: id ?? this.id,
      q: q ?? this.q,
      r: r ?? this.r,
      name: name ?? this.name,
      ownerFaction: ownerFaction ?? this.ownerFaction,
      defenseLevel: defenseLevel ?? this.defenseLevel,
    );
  }
}

class ActivitySession {
  final bool isTracking;
  final double distanceKm;
  final int steps;
  final int activeSeconds;
  final int hexesClaimed;
  final List<Offset> pathPoints; // Grid coordinates representing the GPS trail

  const ActivitySession({
    required this.isTracking,
    required this.distanceKm,
    required this.steps,
    required this.activeSeconds,
    required this.hexesClaimed,
    required this.pathPoints,
  });

  ActivitySession copyWith({
    bool? isTracking,
    double? distanceKm,
    int? steps,
    int? activeSeconds,
    int? hexesClaimed,
    List<Offset>? pathPoints,
  }) {
    return ActivitySession(
      isTracking: isTracking ?? this.isTracking,
      distanceKm: distanceKm ?? this.distanceKm,
      steps: steps ?? this.steps,
      activeSeconds: activeSeconds ?? this.activeSeconds,
      hexesClaimed: hexesClaimed ?? this.hexesClaimed,
      pathPoints: pathPoints ?? this.pathPoints,
    );
  }

  String get durationString {
    final minutes = (activeSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (activeSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class ChatMessage {
  final String id;
  final String username;
  final String message;
  final DateTime timestamp;
  final Faction faction;

  const ChatMessage({
    required this.id,
    required this.username,
    required this.message,
    required this.timestamp,
    required this.faction,
  });
}

class MeetupEvent {
  final String id;
  final String title;
  final String host;
  final DateTime dateTime;
  final int attendeesCount;
  final bool isJoined;
  final double distanceKm;

  const MeetupEvent({
    required this.id,
    required this.title,
    required this.host,
    required this.dateTime,
    required this.attendeesCount,
    required this.isJoined,
    required this.distanceKm,
  });

  MeetupEvent copyWith({
    String? id,
    String? title,
    String? host,
    DateTime? dateTime,
    int? attendeesCount,
    bool? isJoined,
    double? distanceKm,
  }) {
    return MeetupEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      host: host ?? this.host,
      dateTime: dateTime ?? this.dateTime,
      attendeesCount: attendeesCount ?? this.attendeesCount,
      isJoined: isJoined ?? this.isJoined,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }
}

class VirtualBadge {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool isUnlocked;
  final String unlockCriteria;

  const VirtualBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.isUnlocked,
    required this.unlockCriteria,
  });
}
