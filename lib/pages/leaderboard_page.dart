import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';

class LeaderboardPage extends ConsumerStatefulWidget {
  const LeaderboardPage({super.key});

  @override
  ConsumerState<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends ConsumerState<LeaderboardPage> {
  bool _isIndividualView = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CyberTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'LOCAL LEADERBOARD',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: CyberTheme.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          // 1. Sliding Custom Toggle Control
          _buildSlidingToggle(),
          const SizedBox(height: 20),

          // 2. Main Content
          Expanded(
            child: _isIndividualView
                ? _buildIndividualLeaderboard()
                : _buildFactionLeaderboard(),
          ),
        ],
      ),
    );
  }

  // --- Toggle Switch Widget ---
  Widget _buildSlidingToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 48,
      decoration: BoxDecoration(
        color: CyberTheme.surfaceLighter,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: _isIndividualView ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              width: MediaQuery.of(context).size.width / 2.3,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: _isIndividualView
                      ? [CyberTheme.neonBlue.withOpacity(0.7), CyberTheme.neonBlue]
                      : [CyberTheme.neonPink.withOpacity(0.7), CyberTheme.neonPink],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (_isIndividualView ? CyberTheme.neonBlue : CyberTheme.neonPink).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _isIndividualView = true),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Text(
                      'INDIVIDUALS',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _isIndividualView ? Colors.white : CyberTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _isIndividualView = false),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Text(
                      'FACTIONS',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: !_isIndividualView ? Colors.white : CyberTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Individual Owners Leaderboard ---
  Widget _buildIndividualLeaderboard() {
    final user = ref.watch(userProvider);
    
    // Hardcoded Top 3 Individuals
    final top1 = _LeaderboardUser('HexBoss_404', 34, Faction.blue, 'HB', 18, 52.4);
    final top2 = _LeaderboardUser('PinkSlayer', 29, Faction.pink, 'PS', 16, 47.8);
    final top3 = _LeaderboardUser('SpeedyWalker', 24, Faction.neutral, 'SW', 12, 38.2);

    // List 4 to 50 (represented with generator)
    final otherUsers = List.generate(47, (index) {
      final rank = index + 4;
      if (rank == 7) {
        // Current user CyberRunner_99
        return _LeaderboardUser(
          user.username,
          user.weeklyHexesClaimed,
          user.faction,
          'CR',
          user.level,
          user.totalDistanceKm,
          isCurrentUser: true,
        );
      }
      
      final faction = index % 3 == 0 ? Faction.pink : (index % 3 == 1 ? Faction.blue : Faction.neutral);
      final hexes = 22 - (index ~/ 2);
      final names = [
        'ByteStrider', 'VixenCore', 'NeoGlitch', 'LaserSprint', 'HexByte',
        'DataRunner', 'GridGhost', 'GridLock', 'ShadowWalk', 'VoltRunner',
        'PulseMaster', 'ChronoScout', 'CyberWanderer', 'TerranGhost', 'MatrixJog'
      ];
      final name = names[index % names.length] + '_${rank * 10}';
      final initial = name.substring(0, 2).toUpperCase();
      final level = 10 + (index % 8);
      final distance = 35.0 - index;
      
      return _LeaderboardUser(name, hexes, faction, initial, level, distance);
    });

    return Column(
      children: [
        // 1. Solid Gradient Podium display
        _buildPodiumHeader(top1: top1, top2: top2, top3: top3),
        const SizedBox(height: 16),
        // 2. Clickable Ranking list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: otherUsers.length,
            itemBuilder: (context, index) {
              final player = otherUsers[index];
              final rank = index + 4;
              return _buildRankListTile(player, rank);
            },
          ),
        ),
      ],
    );
  }

  // --- Faction Control Leaderboard ---
  Widget _buildFactionLeaderboard() {
    final top1 = _LeaderboardUser('Blue Faction', 48, Faction.blue, 'BF', 0, 0.0);
    final top2 = _LeaderboardUser('Orange Faction', 32, Faction.pink, 'PF', 0, 0.0);
    final top3 = _LeaderboardUser('Neutral Zone', 15, Faction.neutral, 'NZ', 0, 0.0);

    return Column(
      children: [
        const SizedBox(height: 20),
        _buildPodiumHeader(top1: top1, top2: top2, top3: top3, isFactionMode: true),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NEIGHBORHOOD CONTROL STATUS',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: CyberTheme.textPrimary,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 16),
              _buildFactionProgressBar('BLUE FACTION (A)', 0.51, CyberTheme.neonBlue, 'Controls 28 sectors. Dominated canal roads.'),
              const SizedBox(height: 16),
              _buildFactionProgressBar('ORANGE FACTION (B)', 0.34, CyberTheme.neonPink, 'Controls 18 sectors. Active near parks.'),
              const SizedBox(height: 16),
              _buildFactionProgressBar('UNCLAIMED (NEUTRAL)', 0.15, CyberTheme.neutral, '15 unclaimed sectors left. Capture to claim rewards.'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFactionProgressBar(String label, double percentage, Color color, String details) {
    return GestureDetector(
      onTap: () => _showFactionDetailSheet(label, percentage, color, details),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: CyberTheme.cyberpunkCard(
          borderColor: color.withOpacity(0.2),
          borderRadius: 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        color: color,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${(percentage * 100).toInt()}%',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    color: CyberTheme.textPrimary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percentage,
                minHeight: 8,
                backgroundColor: Colors.black.withOpacity(0.06),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tap to view faction sector rosters...',
              style: TextStyle(fontSize: 10, color: CyberTheme.textSecondary.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );
  }

  // --- Solid Gradient Podium Layout ---
  Widget _buildPodiumHeader({
    required _LeaderboardUser top1,
    required _LeaderboardUser top2,
    required _LeaderboardUser top3,
    bool isFactionMode = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 2nd Place Podium
          _buildPodiumColumn(
            user: top2,
            rank: 2,
            height: 105,
            gradient: const LinearGradient(
              colors: [Color(0xFF60A5FA), Color(0xFF2563EB)], // Cobalt Blue Gradient
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            isFaction: isFactionMode,
          ),
          const SizedBox(width: 10),
          // 1st Place Podium
          _buildPodiumColumn(
            user: top1,
            rank: 1,
            height: 140,
            gradient: const LinearGradient(
              colors: [Color(0xFFFBBF24), Color(0xFFD97706)], // Solid Gold Gradient
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            hasCrown: true,
            isFaction: isFactionMode,
          ),
          const SizedBox(width: 10),
          // 3rd Place Podium
          _buildPodiumColumn(
            user: top3,
            rank: 3,
            height: 85,
            gradient: const LinearGradient(
              colors: [Color(0xFFFB923C), Color(0xFFEA580C)], // Sunset Orange Gradient
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            isFaction: isFactionMode,
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumColumn({
    required _LeaderboardUser user,
    required int rank,
    required double height,
    required LinearGradient gradient,
    bool hasCrown = false,
    bool isFaction = false,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasCrown)
            const Icon(
              Icons.emoji_events_rounded, // Trophy icon is more athletic than premium chip
              color: Color(0xFFF59E0B),
              size: 28,
            )
          else
            const SizedBox(height: 28),
          const SizedBox(height: 6),
          // Avatar
          GestureDetector(
            onTap: () => _handleUserClick(user, isFaction),
            child: Container(
              width: rank == 1 ? 56 : 46,
              height: rank == 1 ? 56 : 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: user.faction.color, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: user.faction.color.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
                color: CyberTheme.surface,
              ),
              child: Center(
                child: isFaction
                    ? Icon(
                        _getFactionIcon(user.faction),
                        color: user.faction.color,
                        size: rank == 1 ? 24 : 18,
                      )
                    : Text(
                        user.initials,
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          color: user.faction.color,
                          fontSize: rank == 1 ? 16 : 14,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Username / Name
          Text(
            user.username,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: rank == 1 ? 13 : 11,
              fontWeight: FontWeight.bold,
              color: CyberTheme.textPrimary,
            ),
          ),
          Text(
            '${user.hexes} hexes',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                  color: user.faction.color,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          // Clickable Solid Gradient Podium Bar
          GestureDetector(
            onTap: () => _handleUserClick(user, isFaction),
            child: Container(
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: gradient.colors.first.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 10,
                    child: Icon(
                      Icons.stars,
                      color: Colors.white.withOpacity(0.2),
                      size: rank == 1 ? 32 : 24,
                    ),
                  ),
                  Center(
                    child: Text(
                      '#$rank',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: rank == 1 ? 26 : 20,
                        shadows: [
                          const Shadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getFactionIcon(Faction faction) {
    switch (faction) {
      case Faction.blue:
        return Icons.radar_outlined;
      case Faction.pink:
        return Icons.bolt_rounded;
      case Faction.neutral:
        return Icons.help_outline_rounded;
    }
  }

  // --- Clickable Ranking Item Tile ---
  Widget _buildRankListTile(_LeaderboardUser player, int rank) {
    final factionColor = player.faction.color;
    final isMe = player.isCurrentUser;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _handleUserClick(player, false),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: CyberTheme.cyberpunkCard(
            borderColor: isMe ? CyberTheme.neonYellow : const Color(0xFFE2E8F0),
            borderWidth: isMe ? 1.5 : 1.0,
            borderRadius: 12,
            glow: isMe,
            glowColor: CyberTheme.neonYellow,
          ),
          child: Row(
            children: [
              // Rank Position
              SizedBox(
                width: 30,
                child: Text(
                  '#$rank',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    color: isMe ? CyberTheme.neonYellow : CyberTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              // Faction Bar indicator
              Container(
                width: 4,
                height: 32,
                decoration: BoxDecoration(
                  color: factionColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              // User Avatar
              CircleAvatar(
                radius: 16,
                backgroundColor: factionColor.withOpacity(0.08),
                child: Text(
                  player.initials,
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    color: factionColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Username
              Expanded(
                child: Text(
                  player.username + (isMe ? ' (You)' : ''),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                        color: isMe ? CyberTheme.neonYellow : CyberTheme.textPrimary,
                      ),
                ),
              ),
              // Hex count
              Text(
                '${player.hexes} hexes',
                style: GoogleFonts.outfit(
                  color: factionColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Click Interactive Handler Sheet Functions ---
  void _handleUserClick(_LeaderboardUser player, bool isFaction) {
    if (isFaction) {
      final details = player.username == 'Blue Faction'
          ? 'Controls 28 sectors. Dominated canal roads.'
          : (player.username == 'Orange Faction'
              ? 'Controls 18 sectors. Active near parks.'
              : '15 unclaimed sectors left. Capture to claim rewards.');
      _showFactionDetailSheet(player.username, player.hexes / 100.0, player.faction.color, details);
    } else {
      _showUserDetailSheet(player);
    }
  }

  void _showUserDetailSheet(_LeaderboardUser player) {
    final factionColor = player.faction.color;

    showModalBottomSheet(
      context: context,
      backgroundColor: CyberTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final friends = ref.watch(friendsProvider);
            final isFriend = friends.contains(player.username);
            final user = ref.watch(userProvider);
            final isMe = player.username == user.username;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: factionColor.withOpacity(0.08),
                          child: Text(
                            player.initials,
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: factionColor),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              player.username,
                              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: CyberTheme.textPrimary),
                            ),
                            Text(
                              player.faction.nameString.toUpperCase(),
                              style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: factionColor, letterSpacing: 1.0),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: factionColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Lv. ${player.level}',
                            style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: factionColor),
                          ),
                        ),
                        if (!isMe) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              isFriend ? Icons.person_remove_outlined : Icons.person_add_alt_1_rounded,
                              color: isFriend ? CyberTheme.neonRed : CyberTheme.neonBlue,
                            ),
                            tooltip: isFriend ? 'Remove Friend' : 'Add Friend',
                            onPressed: () {
                              ref.read(friendsProvider.notifier).toggleFriend(player.username);
                              _showToast(isFriend
                                  ? 'Removed ${player.username} from friends.'
                                  : 'Added ${player.username} as friend!');
                            },
                          ),
                        ],
                      ],
                    ),
                    const Divider(height: 32, color: Colors.black12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildPopupStat('WEEKLY CAPTURES', '${player.hexes}', 'SECTORS', factionColor),
                        _buildPopupStat('TOTAL DISTANCE', '${player.distance.toStringAsFixed(1)}', 'KM', CyberTheme.textPrimary),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _showToast('Assault Challenge sent to ${player.username}! Waiting for lock sync.');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: factionColor,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.bolt_rounded, size: 18),
                            label: const Text('CHALLENGE RUNNER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _showToast('Chat window opened for ${player.username}.');
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: CyberTheme.textPrimary,
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.forum_outlined, size: 18),
                            label: const Text('SEND MESSAGE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildPopupStat(String label, String value, String unit, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: CyberTheme.textSecondary),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(width: 4),
            Text(
              unit,
              style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: CyberTheme.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  void _showFactionDetailSheet(String label, double percent, Color color, String details) {
    showModalBottomSheet(
      context: context,
      backgroundColor: CyberTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      label,
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: CyberTheme.textPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '${(percent * 100).toInt()}% Total Neighborhood Control',
                  style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: color),
                ),
                const Divider(height: 30, color: Colors.black12),
                Text(
                  'REGIONAL SECTOR ROSTER',
                  style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: CyberTheme.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  details,
                  style: const TextStyle(fontSize: 14, color: CyberTheme.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showToast('Faction operations sync established. Sector radar locked.');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('JOIN REGIONAL RADAR', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: CyberTheme.surface,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(8),
        ),
        content: Text(
          message,
          style: GoogleFonts.outfit(color: CyberTheme.textPrimary),
        ),
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      double result = number / 1000.0;
      return '${result.toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

// --- Internal mock data representation ---
class _LeaderboardUser {
  final String username;
  final int hexes;
  final Faction faction;
  final String initials;
  final int level;
  final double distance;
  final bool isCurrentUser;

  _LeaderboardUser(
    this.username,
    this.hexes,
    this.faction,
    this.initials,
    this.level,
    this.distance, {
    this.isCurrentUser = false,
  });
}
