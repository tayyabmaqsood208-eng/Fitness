import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';

// State provider to track the equipped badge title
final equippedTitleProvider = StateProvider<String?>((ref) => null);

// State provider to track the active targeted badge mission
final activeMissionProvider = StateProvider<String?>((ref) => null);

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final badges = ref.watch(badgesProvider);
    final equippedTitle = ref.watch(equippedTitleProvider);
    final activeMissionId = ref.watch(activeMissionProvider);

    final expPercent = user.currentExp / user.nextLevelExp;

    return Scaffold(
      backgroundColor: CyberTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'ATHLETE PROFILE',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: CyberTheme.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),

            // 1. EXP Progress Ring & Custom Profile Actions
            _buildAvatarExpHeader(context, ref, user, expPercent, equippedTitle),
            const SizedBox(height: 32),

            // 2. Targeted Active Mission Tracker
            if (activeMissionId != null) ...[
              _buildActiveMissionTracker(context, ref, badges, activeMissionId),
              const SizedBox(height: 24),
            ],

            // 3. Lifetime Stats Grid Title
            _buildSectionHeader(context, 'LIFETIME ATHLETIC STATS'),
            const SizedBox(height: 12),

            // 3. Multicolored 2x2 Lifetime Stats Grid
            _buildStatsGrid(context, user),
            const SizedBox(height: 32),

            // 4. Virtual Badges Title
            _buildSectionHeader(context, 'TROPHIES & COLLECTIBLES'),
            const SizedBox(height: 12),

            // 4. Interactive Virtual Badges Grid
            _buildBadgesGrid(context, ref, badges, activeMissionId),
            const SizedBox(height: 32),

            // 5. Friends & Teammates Section
            _buildFriendsSection(context, ref),
            const SizedBox(height: 32),

            // 6. System Simulator Console (Interactive testing panel)
            _buildSystemConsole(context, ref, user),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- Avatar & EXP Progress Ring ---
  Widget _buildAvatarExpHeader(
    BuildContext context,
    WidgetRef ref,
    User user,
    double expPercent,
    String? equippedTitle,
  ) {
    final factionColor = user.faction.color;

    return Column(
      children: [
        GestureDetector(
          onTap: () => _showQuickSettingsSheet(context, ref, user),
          child: Tooltip(
            message: 'Tap to configure profile',
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glowing backdrop circle
                Container(
                  width: 114,
                  height: 114,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: factionColor.withOpacity(0.15),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                // Circular EXP Progress track
                SizedBox(
                  width: 108,
                  height: 108,
                  child: CircularProgressIndicator(
                    value: expPercent,
                    strokeWidth: 5.5,
                    backgroundColor: Colors.black.withOpacity(0.05),
                    valueColor: AlwaysStoppedAnimation<Color>(factionColor),
                  ),
                ),
                // Profile Avatar Initial
                CircleAvatar(
                  radius: 46,
                  backgroundColor: CyberTheme.surface,
                  child: CircleAvatar(
                    radius: 43,
                    backgroundColor: factionColor.withOpacity(0.08),
                    child: Text(
                      user.username.isNotEmpty ? user.username.substring(0, 2).toUpperCase() : 'CR',
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: factionColor,
                      ),
                    ),
                  ),
                ),
                // Level Chip tag
                Positioned(
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: factionColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: factionColor.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      'Lv. ${user.level}',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Username and Edit button
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              user.username,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: 24,
                    letterSpacing: 0.5,
                  ),
            ),
            const SizedBox(width: 6),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18, color: CyberTheme.textSecondary),
              onPressed: () => _showRenameDialog(context, ref, user.username),
              constraints: const BoxConstraints(),
              padding: EdgeInsets.zero,
            ),
          ],
        ),

        // Equipped Title Badge (if unlocked and equipped)
        if (equippedTitle != null) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: factionColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: factionColor.withOpacity(0.3), width: 0.8),
            ),
            child: Text(
              equippedTitle.toUpperCase(),
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: factionColor,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],

        const SizedBox(height: 6),
        Text(
          user.faction.nameString.toUpperCase(),
          style: GoogleFonts.outfit(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: factionColor,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${user.currentExp} / ${user.nextLevelExp} EXP to next level',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: CyberTheme.textSecondary,
                fontSize: 12,
              ),
        ),
      ],
    );
  }

  // --- Active Targeted Mission Tracker Card ---
  Widget _buildActiveMissionTracker(
    BuildContext context,
    WidgetRef ref,
    List<VirtualBadge> badges,
    String missionId,
  ) {
    final badge = badges.firstWhere((b) => b.id == missionId, orElse: () => badges.first);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: CyberTheme.cyberpunkCard(
        borderColor: CyberTheme.neonYellow.withOpacity(0.5),
        borderWidth: 1.5,
        borderRadius: 14,
        glow: true,
        glowColor: CyberTheme.neonYellow.withOpacity(0.1),
      ),
      child: Row(
        children: [
          Icon(badge.icon, color: CyberTheme.neonYellow, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ACTIVE MISSION TARGET',
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: CyberTheme.neonYellow,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  badge.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                Text(
                  badge.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.cancel_outlined, color: CyberTheme.textSecondary, size: 20),
            onPressed: () {
              ref.read(activeMissionProvider.notifier).state = null;
            },
          ),
        ],
      ),
    );
  }

  // --- Section Title ---
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: CyberTheme.textPrimary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // --- 2x2 Lifetime Stats Grid (Multicolored) ---
  Widget _buildStatsGrid(BuildContext context, User user) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.35,
      children: [
        _buildStatTile(
          context: context,
          label: 'TOTAL DISTANCE',
          value: '${user.totalDistanceKm}',
          unit: 'KM',
          icon: Icons.speed_rounded,
          borderColor: const Color(0xFF3B82F6), // Cobalt Blue Accent
          cardColor: const Color(0xFFEFF6FF),   // Soft Blue Fill
          tipTitle: 'Log Distance',
          tipText: 'Log running distance during scouting runs to fortify sectors. Keep moving to claim surrounding territories.',
        ),
        _buildStatTile(
          context: context,
          label: 'TOTAL STEPS',
          value: _formatNumber(user.totalSteps),
          unit: 'STEPS',
          icon: Icons.directions_walk_rounded,
          borderColor: const Color(0xFFF97316), // Sunset Coral Accent
          cardColor: const Color(0xFFFFF7ED),   // Soft Orange/Coral Fill
          tipTitle: 'Maintain Step Rate',
          tipText: 'Step count represents active walking or running pacing. Higher step counts translate directly to faster local captures.',
        ),
        _buildStatTile(
          context: context,
          label: 'HEXES CONQUERED',
          value: '${user.neutralHexesConquered}',
          unit: 'SECTORS',
          icon: Icons.grid_view_rounded,
          borderColor: const Color(0xFF10B981), // Emerald Accent
          cardColor: const Color(0xFFECFDF5),   // Soft Emerald Green Fill
          tipTitle: 'Conquer Neutral Zones',
          tipText: 'Claim unclaimed grey sectors on the map to start faction dominance. Neutral zones require zero initial assault effort.',
        ),
        _buildStatTile(
          context: context,
          label: 'ENEMY LIBERATED',
          value: '${user.enemyHexesLiberated}',
          unit: 'SECTORS',
          icon: Icons.shield_outlined,
          borderColor: const Color(0xFFF59E0B), // Gold Accent
          cardColor: const Color(0xFFFEF3C7),   // Soft Amber Fill
          tipTitle: 'Liberate Enemy Zones',
          tipText: 'Invade orange faction grids by logging activities inside their sectors to shift zoning control in your community.',
        ),
      ],
    );
  }

  Widget _buildStatTile({
    required BuildContext context,
    required String label,
    required String value,
    required String unit,
    required IconData icon,
    required Color borderColor,
    required Color cardColor,
    required String tipTitle,
    required String tipText,
  }) {
    return GestureDetector(
      onTap: () => _showStatDetailSheet(context, label, value, unit, icon, borderColor, tipTitle, tipText),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor.withOpacity(0.2), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: borderColor.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: borderColor, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: CyberTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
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
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: CyberTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Badges Grid ---
  Widget _buildBadgesGrid(
    BuildContext context,
    WidgetRef ref,
    List<VirtualBadge> badges,
    String? activeMissionId,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: badges.length,
      itemBuilder: (context, index) {
        final badge = badges[index];
        return _buildBadgeItem(context, ref, badge, activeMissionId);
      },
    );
  }

  Widget _buildBadgeItem(
    BuildContext context,
    WidgetRef ref,
    VirtualBadge badge,
    String? activeMissionId,
  ) {
    final isTargeted = activeMissionId == badge.id;
    final borderColor = badge.isUnlocked
        ? (isTargeted ? CyberTheme.neonYellow : CyberTheme.neonBlue.withOpacity(0.4))
        : (isTargeted ? CyberTheme.neonYellow : const Color(0xFFE2E8F0));

    return GestureDetector(
      onTap: () => _showBadgeDialog(context, ref, badge, isTargeted),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: CyberTheme.cyberpunkCard(
          borderColor: borderColor,
          borderWidth: isTargeted ? 1.8 : 1.0,
          borderRadius: 14,
          glow: badge.isUnlocked || isTargeted,
          glowColor: isTargeted ? CyberTheme.neonYellow : CyberTheme.neonBlue,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Badge Icon Frame
            Stack(
              alignment: Alignment.center,
              children: [
                // Circle backing track
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: badge.isUnlocked
                        ? CyberTheme.neonBlue.withOpacity(0.08)
                        : Colors.black.withOpacity(0.03),
                    border: Border.all(
                      color: badge.isUnlocked ? CyberTheme.neonBlue.withOpacity(0.2) : Colors.transparent,
                    ),
                  ),
                ),
                // Icon
                Icon(
                  badge.icon,
                  color: badge.isUnlocked ? CyberTheme.neonBlue : CyberTheme.textSecondary.withOpacity(0.3),
                  size: 24,
                ),
                // Lock overlay indicator
                if (!badge.isUnlocked)
                  Positioned(
                    bottom: -1,
                    right: -1,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: CyberTheme.surface,
                      ),
                      child: Icon(
                        Icons.lock,
                        color: CyberTheme.textSecondary.withOpacity(0.4),
                        size: 11,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // Title
            Text(
              badge.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: badge.isUnlocked ? CyberTheme.textPrimary : CyberTheme.textSecondary.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 4),
            // Criteria snippet
            Expanded(
              child: Text(
                badge.unlockCriteria,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 8,
                      color: CyberTheme.textSecondary,
                      height: 1.1,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- System Console Simulator Panel ---
  Widget _buildSystemConsole(BuildContext context, WidgetRef ref, User user) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: CyberTheme.cyberpunkCard(
        borderColor: const Color(0xFFE2E8F0),
        borderRadius: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.settings_suggest, color: CyberTheme.textSecondary, size: 20),
              const SizedBox(width: 8),
              Text(
                'SYSTEM SIMULATOR CONTROLS',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: CyberTheme.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Use the buttons below to interactively test state updates (e.g. watch the progress ring level up or switch faction styles on the fly).',
            style: TextStyle(fontSize: 11, color: CyberTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // 1. Gain EXP
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref.read(userProvider.notifier).addExp(500);
                    _showToast(context, 'Gained +500 EXP! Check Level progress.');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CyberTheme.surfaceLighter,
                    foregroundColor: CyberTheme.neonBlue,
                    side: const BorderSide(color: CyberTheme.neonBlue, width: 0.8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.bolt, size: 16),
                  label: const Text('GAIN 500 EXP', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 10),
              // 2. Reassign Team Faction
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    final nextFaction = user.faction == Faction.blue ? Faction.pink : Faction.blue;
                    ref.read(userProvider.notifier).updateFaction(nextFaction);
                    _showToast(context, 'Faction changed to ${nextFaction.nameString}!');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CyberTheme.surfaceLighter,
                    foregroundColor: CyberTheme.neonPink,
                    side: const BorderSide(color: CyberTheme.neonPink, width: 0.8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.compare_arrows_rounded, size: 16),
                  label: const Text('SWAP FACTION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // 3. Reset Progress
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () {
                ref.read(userProvider.notifier).resetStats();
                ref.read(equippedTitleProvider.notifier).state = null;
                ref.read(activeMissionProvider.notifier).state = null;
                _showToast(context, 'Progress stats have been reset to Level 1.');
              },
              style: TextButton.styleFrom(
                foregroundColor: CyberTheme.neonRed,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.restart_alt_outlined, size: 16),
              label: const Text('RESET ALL USER PROGRESS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // --- Interaction Dialog Actions ---

  // Stat detail bottom sheet
  void _showStatDetailSheet(
    BuildContext context,
    String label,
    String value,
    String unit,
    IconData icon,
    Color color,
    String tipTitle,
    String tipText,
  ) {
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
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      label,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: CyberTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  '$value $unit',
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const Divider(height: 30, color: Colors.black12),
                Text(
                  tipTitle.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: CyberTheme.textPrimary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tipText,
                  style: const TextStyle(fontSize: 14, color: CyberTheme.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CyberTheme.surfaceLighter,
                      foregroundColor: CyberTheme.textPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('DISMISS'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Badge/Trophy modal details popup
  void _showBadgeDialog(
    BuildContext context,
    WidgetRef ref,
    VirtualBadge badge,
    bool isAlreadyTargeted,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: CyberTheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              CircleAvatar(
                radius: 36,
                backgroundColor: badge.isUnlocked
                    ? CyberTheme.neonBlue.withOpacity(0.08)
                    : Colors.black.withOpacity(0.03),
                child: Icon(badge.icon, color: badge.isUnlocked ? CyberTheme.neonBlue : CyberTheme.textSecondary.withOpacity(0.4), size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                badge.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badge.isUnlocked ? CyberTheme.neonGreen.withOpacity(0.12) : Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badge.isUnlocked ? 'UNLOCKED' : 'LOCKED',
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badge.isUnlocked ? CyberTheme.neonGreen : CyberTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                badge.description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: CyberTheme.textSecondary, height: 1.4),
              ),
              const Divider(height: 30, color: Colors.black12),
              Text(
                'Unlock Target Criteria:',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: CyberTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                badge.unlockCriteria,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: CyberTheme.textSecondary),
              ),
              const SizedBox(height: 24),
              // Buttons
              if (badge.isUnlocked) ...[
                // Action: Equip Title
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(equippedTitleProvider.notifier).state = badge.title;
                      Navigator.pop(context);
                      _showToast(context, '"${badge.title}" equipped as title!');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CyberTheme.neonBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('EQUIP TITLE', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ] else ...[
                // Action: Target Mission
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (isAlreadyTargeted) {
                        ref.read(activeMissionProvider.notifier).state = null;
                        Navigator.pop(context);
                        _showToast(context, 'Removed from active mission target.');
                      } else {
                        ref.read(activeMissionProvider.notifier).state = badge.id;
                        Navigator.pop(context);
                        _showToast(context, '"${badge.title}" set as active mission target!');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isAlreadyTargeted ? CyberTheme.neonRed : CyberTheme.neonYellow,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      isAlreadyTargeted ? 'UNPIN MISSION' : 'TARGET THIS MISSION',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CLOSE'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Quick settings bottom sheet
  void _showQuickSettingsSheet(BuildContext context, WidgetRef ref, User user) {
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
                Text(
                  'PROFILE CONTROLS',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: CyberTheme.neonBlue),
                  title: const Text('Change Username'),
                  subtitle: const Text('Edit display name on leaderboards and chat boards'),
                  onTap: () {
                    Navigator.pop(context);
                    _showRenameDialog(context, ref, user.username);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.radar, color: CyberTheme.neonPink),
                  title: const Text('Switch Faction Team'),
                  subtitle: Text('Currently: ${user.faction.nameString}'),
                  onTap: () {
                    final nextFaction = user.faction == Faction.blue ? Faction.pink : Faction.blue;
                    ref.read(userProvider.notifier).updateFaction(nextFaction);
                    Navigator.pop(context);
                    _showToast(context, 'Joined ${nextFaction.nameString}!');
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  // Rename Dialog
  void _showRenameDialog(BuildContext context, WidgetRef ref, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: CyberTheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('RENAME PROFILE', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: CyberTheme.textPrimary),
            decoration: InputDecoration(
              hintText: 'Enter new runner handle...',
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: CyberTheme.neonBlue)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  ref.read(userProvider.notifier).updateUsername(controller.text);
                  Navigator.pop(context);
                  _showToast(context, 'Name updated to "${controller.text.trim()}"!');
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: CyberTheme.neonBlue, foregroundColor: Colors.white),
              child: const Text('SAVE'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFriendsSection(BuildContext context, WidgetRef ref) {
    final friends = ref.watch(friendsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionHeader(context, 'TEAM SQUAD / FRIENDS'),
            TextButton.icon(
              onPressed: () => _showAddFriendDialog(context, ref),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 16, color: CyberTheme.neonBlue),
              label: Text(
                'ADD FRIEND',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: CyberTheme.neonBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (friends.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: CyberTheme.cyberpunkCard(
              borderColor: const Color(0xFFE2E8F0),
              borderRadius: 14,
            ),
            child: Text(
              'No squad members added yet. Search tags to add teammates.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: CyberTheme.textSecondary.withOpacity(0.8)),
            ),
          )
        else
          Container(
            height: 72,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: friends.length,
              itemBuilder: (context, index) {
                final friendName = friends[index];
                // Mock Faction and levels for initials
                final faction = index % 2 == 0 ? Faction.blue : Faction.pink;
                final initials = friendName.substring(0, 2).toUpperCase();

                return GestureDetector(
                  onTap: () => _showFriendProfileSheet(context, ref, friendName, faction, initials),
                  child: Container(
                    margin: const EdgeInsets.only(right: 16),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: faction.color.withOpacity(0.08),
                          child: Text(
                            initials,
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: faction.color,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          friendName,
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: CyberTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _showAddFriendDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: CyberTheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('ADD SQUAD MEMBER', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: CyberTheme.textPrimary),
            decoration: InputDecoration(
              hintText: 'Enter runner tag (e.g. LaserSprint)...',
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: CyberTheme.neonBlue)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  ref.read(friendsProvider.notifier).toggleFriend(name);
                  Navigator.pop(context);
                  _showToast(context, '$name added to squad friends!');
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: CyberTheme.neonBlue, foregroundColor: Colors.white),
              child: const Text('ADD'),
            ),
          ],
        );
      },
    );
  }

  void _showFriendProfileSheet(BuildContext context, WidgetRef ref, String name, Faction faction, String initials) {
    final factionColor = faction.color;
    // Mock details
    final int level = name == 'VixenCore' ? 16 : (name == 'ByteStrider' ? 11 : 14);
    final double distance = name == 'VixenCore' ? 31.8 : (name == 'ByteStrider' ? 22.5 : 42.1);
    final int hexes = name == 'VixenCore' ? 13 : (name == 'ByteStrider' ? 8 : 18);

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
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: factionColor.withOpacity(0.08),
                      child: Text(
                        initials,
                        style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: factionColor),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: CyberTheme.textPrimary),
                        ),
                        Text(
                          faction.nameString.toUpperCase(),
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
                        'Lv. $level',
                        style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: factionColor),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.person_remove_outlined, color: CyberTheme.neonRed),
                      tooltip: 'Remove Friend',
                      onPressed: () {
                        ref.read(friendsProvider.notifier).toggleFriend(name);
                        Navigator.pop(context);
                        _showToast(context, 'Removed $name from squad.');
                      },
                    ),
                  ],
                ),
                const Divider(height: 32, color: Colors.black12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WEEKLY SECTORS',
                          style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: CyberTheme.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '$hexes',
                              style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: factionColor),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'SECTORS',
                              style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: CyberTheme.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL DISTANCE',
                          style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: CyberTheme.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${distance.toStringAsFixed(1)}',
                              style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: CyberTheme.textPrimary),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'KM',
                              style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: CyberTheme.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _showToast(context, 'Workout Challenge sent to $name! Syncing GPS.');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: factionColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.bolt, size: 18),
                        label: const Text('CHALLENGE RUNNER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _showToast(context, 'Chat session initialized with $name.');
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: CyberTheme.textPrimary,
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.forum_outlined, size: 18),
                        label: const Text('DIRECT CHAT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showToast(BuildContext context, String message) {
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
