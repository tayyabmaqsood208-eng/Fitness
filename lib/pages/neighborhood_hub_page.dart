import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import 'leaderboard_page.dart';

class NeighborhoodHubPage extends ConsumerStatefulWidget {
  const NeighborhoodHubPage({super.key});

  @override
  ConsumerState<NeighborhoodHubPage> createState() => _NeighborhoodHubPageState();
}

class _NeighborhoodHubPageState extends ConsumerState<NeighborhoodHubPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hexes = ref.watch(territoryHexesProvider);
    final chatMessages = ref.watch(chatProvider);
    final meetups = ref.watch(meetupProvider);
    final user = ref.watch(userProvider);

    // Listen to chat updates to automatically scroll to bottom
    ref.listen<List<ChatMessage>>(chatProvider, (previous, next) {
      if (previous != null && next.length > previous.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom();
        });
      }
    });

    // Compute sector breakdown
    final totalHexes = hexes.length;
    final blueCount = hexes.where((h) => h.ownerFaction == Faction.blue).length;
    final pinkCount = hexes.where((h) => h.ownerFaction == Faction.pink).length;
    final neutralCount = totalHexes - (blueCount + pinkCount);

    return Scaffold(
      backgroundColor: CyberTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'NEIGHBORHOOD HUB',
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: CyberTheme.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          // 1. Interactive Zone Sector Header & Stats Banner
          _buildZoneHeader(hexes, blueCount, pinkCount, neutralCount),
          const SizedBox(height: 12),

          // 2. Tab Bar Selector
          _buildTabBar(),
          const SizedBox(height: 8),

          // 3. Tab Bar View Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildChatTab(chatMessages, user),
                _buildMeetupTab(meetups),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Sector Breakdown Header Card ---
  Widget _buildZoneHeader(List<TerritoryHex> hexes, int blue, int pink, int neutral) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: CyberTheme.cyberpunkCard(
        borderColor: CyberTheme.neonBlue.withOpacity(0.2),
        borderRadius: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sector 4-B / Faisalabad Central',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: CyberTheme.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: CyberTheme.neonBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'REGIONAL RADAR',
                  style: GoogleFonts.outfit(
                    fontSize: 9,
                    color: CyberTheme.neonBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildZoneStatItem(context, 'Blue Faction', blue, CyberTheme.neonBlue, hexes, Faction.blue),
              _buildZoneStatItem(context, 'Orange Faction', pink, CyberTheme.neonPink, hexes, Faction.pink),
              _buildZoneStatItem(context, 'Neutral', neutral, CyberTheme.neutral, hexes, Faction.neutral),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildZoneStatItem(
    BuildContext context,
    String label,
    int count,
    Color color,
    List<TerritoryHex> hexes,
    Faction faction,
  ) {
    return InkWell(
      onTap: () => _showSectorListSheet(label, color, hexes, faction),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$count hexes',
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: CyberTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Tab Bar Navigation ---
  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.black.withOpacity(0.06), width: 1),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorColor: CyberTheme.neonBlue,
        indicatorWeight: 3,
        labelColor: CyberTheme.neonBlue,
        unselectedLabelColor: CyberTheme.textSecondary,
        labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13),
        unselectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13),
        tabs: const [
          Tab(text: 'CHAT ROOM'),
          Tab(text: 'BULLETIN BOARD'),
        ],
      ),
    );
  }

  // --- Chat Tab View ---
  Widget _buildChatTab(List<ChatMessage> messages, User currentUser) {
    return Column(
      children: [
        // Chat Log List
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              final isMe = msg.username == currentUser.username;
              return _buildChatBubble(msg, isMe);
            },
          ),
        ),

        // Chat Input Field
        Container(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 8),
          decoration: BoxDecoration(
            color: CyberTheme.background,
            border: Border(top: BorderSide(color: Colors.black.withOpacity(0.06))),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatController,
                  style: GoogleFonts.inter(color: CyberTheme.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Broadcast coordinates or chat...',
                    hintStyle: GoogleFonts.inter(color: CyberTheme.textSecondary.withOpacity(0.5)),
                    filled: true,
                    fillColor: CyberTheme.surfaceLighter,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.black.withOpacity(0.06)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: CyberTheme.neonBlue),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [CyberTheme.neonBlue, Color(0xFF0070FF)],
                  ),
                ),
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: () {
                    if (_chatController.text.trim().isNotEmpty) {
                      ref.read(chatProvider.notifier).sendMessage(
                            _chatController.text,
                            currentUser.username,
                            currentUser.faction,
                          );
                      _chatController.clear();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChatBubble(ChatMessage msg, bool isMe) {
    final factionColor = msg.faction.color;
    final timeStr = '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}';
    final initial = msg.username.isNotEmpty ? msg.username.substring(0, 2).toUpperCase() : 'HB';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => _showChatterProfileSheet(msg),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMe) ...[
                CircleAvatar(
                  radius: 14,
                  backgroundColor: factionColor.withOpacity(0.12),
                  child: Text(
                    initial,
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: factionColor),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.70,
                ),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isMe ? CyberTheme.neonBlue.withOpacity(0.08) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(0),
                    bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(16),
                  ),
                  border: Border.all(
                    color: isMe ? CyberTheme.neonBlue.withOpacity(0.3) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          msg.username,
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: factionColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timeStr,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 8),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      msg.message,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: isMe ? CyberTheme.neonBlue : CyberTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 14,
                  backgroundColor: factionColor.withOpacity(0.12),
                  child: Text(
                    initial,
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: factionColor),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // --- Bulletin / Meetups Tab View ---
  Widget _buildMeetupTab(List<MeetupEvent> meetups) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: meetups.length,
      itemBuilder: (context, index) {
        final event = meetups[index];
        return _buildMeetupCard(event);
      },
    );
  }

  Widget _buildMeetupCard(MeetupEvent event) {
    final cardBorderColor = event.isJoined ? CyberTheme.neonGreen : const Color(0xFFE2E8F0);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _showMeetupItinerarySheet(event),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: CyberTheme.cyberpunkCard(
            borderColor: cardBorderColor,
            borderWidth: event.isJoined ? 1.5 : 1.0,
            borderRadius: 14,
            glow: event.isJoined,
            glowColor: CyberTheme.neonGreen.withOpacity(0.1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      event.title,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${event.distanceKm} KM',
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        color: CyberTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.person_outline_rounded, color: CyberTheme.textSecondary, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'Host: ${event.host}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  const Icon(Icons.calendar_today_rounded, color: CyberTheme.textSecondary, size: 13),
                  const SizedBox(width: 4),
                  Text(
                    '${event.dateTime.month}/${event.dateTime.day}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const Divider(color: Colors.black12, height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'REGISTRATIONS',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${event.attendeesCount} Runners joining',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: event.isJoined ? CyberTheme.neonGreen : CyberTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  // Clickable join button action
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(meetupProvider.notifier).toggleJoin(event.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: event.isJoined
                          ? CyberTheme.neonGreen.withOpacity(0.12)
                          : CyberTheme.surfaceLighter,
                      foregroundColor: event.isJoined ? CyberTheme.neonGreen : CyberTheme.textPrimary,
                      side: BorderSide(
                        color: event.isJoined ? CyberTheme.neonGreen : Colors.black.withOpacity(0.12),
                        width: 1.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    icon: Icon(
                      event.isJoined ? Icons.check_circle : Icons.add_circle_outline,
                      size: 15,
                    ),
                    label: Text(
                      event.isJoined ? "I'M JOINING" : 'JOIN EVENT',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Interactive Dialogs & Bottom Sheet Actions ---

  // Shows list of sectors owned by a faction
  void _showSectorListSheet(String factionName, Color factionColor, List<TerritoryHex> hexes, Faction faction) {
    final factionHexes = hexes.where((h) => h.ownerFaction == faction).toList();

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: factionColor),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          factionName.toUpperCase(),
                          style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: CyberTheme.textPrimary),
                        ),
                      ],
                    ),
                    Text(
                      '${factionHexes.length} Zones',
                      style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: factionColor),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'List of neighborhood sectors captured in Faisalabad Central.',
                  style: TextStyle(fontSize: 12, color: CyberTheme.textSecondary.withOpacity(0.8)),
                ),
                const Divider(height: 24),
                Expanded(
                  child: factionHexes.isEmpty
                      ? const Center(child: Text('No sectors controlled in this neighborhood.'))
                      : ListView.builder(
                          itemCount: factionHexes.length,
                          itemBuilder: (context, index) {
                            final hex = factionHexes[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.map, color: factionColor, size: 20),
                              title: Text(hex.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              subtitle: Text('Axial Coordinates: (${hex.q}, ${hex.r})'),
                              trailing: Text(
                                '${(hex.defenseLevel * 100).toInt()}% Def',
                                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: factionColor, fontSize: 12),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 12),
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
                    child: const Text('CLOSE'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Tapping chat sender opens a bottom profile sheet (just like leaderboards)
  void _showChatterProfileSheet(ChatMessage msg) {
    // Generate mock stats based on user name
    int level = 12;
    double distance = 28.4;
    int hexes = 12;
    if (msg.username == 'NeoGlitch') {
      level = 15; distance = 42.1; hexes = 18;
    } else if (msg.username == 'LaserSprint') {
      level = 17; distance = 64.2; hexes = 28;
    } else if (msg.username == 'VixenCore') {
      level = 16; distance = 31.8; hexes = 13;
    } else if (msg.username == 'ByteStrider') {
      level = 11; distance = 22.5; hexes = 8;
    } else if (msg.username == 'CyberRunner_99') {
      final user = ref.read(userProvider);
      level = user.level; distance = user.totalDistanceKm; hexes = user.weeklyHexesClaimed;
    }

    final initial = msg.username.isNotEmpty ? msg.username.substring(0, 2).toUpperCase() : 'HB';
    final factionColor = msg.faction.color;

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
            final isFriend = friends.contains(msg.username);
            final user = ref.watch(userProvider);
            final isMe = msg.username == user.username;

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
                            initial,
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: factionColor),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.username,
                              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: CyberTheme.textPrimary),
                            ),
                            Text(
                              msg.faction.nameString.toUpperCase(),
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
                        if (!isMe) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              isFriend ? Icons.person_remove_outlined : Icons.person_add_alt_1_rounded,
                              color: isFriend ? CyberTheme.neonRed : CyberTheme.neonBlue,
                            ),
                            tooltip: isFriend ? 'Remove Friend' : 'Add Friend',
                            onPressed: () {
                              ref.read(friendsProvider.notifier).toggleFriend(msg.username);
                              _showToast(isFriend
                                  ? 'Removed ${msg.username} from friends.'
                                  : 'Added ${msg.username} as friend!');
                            },
                          ),
                        ],
                      ],
                    ),
                    const Divider(height: 32, color: Colors.black12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildPopupStat('WEEKLY SECTORS', '$hexes', 'SECTORS', factionColor),
                        _buildPopupStat('TOTAL DISTANCE', '${distance.toStringAsFixed(1)}', 'KM', CyberTheme.textPrimary),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _showToast('Workout Challenge sent to ${msg.username}! Syncing GPS coordinates.');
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
                              _showToast('Chat session initialized with ${msg.username}.');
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

  // Shows comprehensive meetup itinerary dialog
  void _showMeetupItinerarySheet(MeetupEvent event) {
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: CyberTheme.textPrimary),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${event.distanceKm} KM',
                        style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Event Hosted by ${event.host}. Sync with team members.',
                  style: TextStyle(fontSize: 12, color: CyberTheme.textSecondary.withOpacity(0.8)),
                ),
                const Divider(height: 24, color: Colors.black12),
                Text(
                  'RUNNING ITINERARY & ROUTE',
                  style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: CyberTheme.textPrimary),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Route covers a central circle around clock towers and adjoining park sectors. Meet up near the central entry gate. Faction guards will protect grid control.',
                  style: TextStyle(fontSize: 13, color: CyberTheme.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('RSVPs', style: TextStyle(fontSize: 10, color: CyberTheme.textSecondary)),
                        Text(
                          '${event.attendeesCount} Runners Active',
                          style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: CyberTheme.neonBlue),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(meetupProvider.notifier).toggleJoin(event.id);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: event.isJoined ? CyberTheme.neonRed.withOpacity(0.12) : CyberTheme.neonBlue,
                        foregroundColor: event.isJoined ? CyberTheme.neonRed : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      child: Text(
                        event.isJoined ? 'LEAVE EVENT' : 'RSVP JOIN NOW',
                        style: const TextStyle(fontWeight: FontWeight.bold),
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
}
