import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/theme.dart';
import '../providers/providers.dart';
import 'map_dashboard_page.dart';
import 'leaderboard_page.dart';
import 'neighborhood_hub_page.dart';
import 'profile_page.dart';

class ShellPage extends ConsumerStatefulWidget {
  const ShellPage({super.key});

  @override
  ConsumerState<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends ConsumerState<ShellPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    MapDashboardPage(),
    LeaderboardPage(),
    NeighborhoodHubPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final workout = ref.watch(activeWorkoutProvider);
    final isScoutingActive = workout.isTracking;

    return Scaffold(
      body: IndexedStack(
        index: isScoutingActive ? 0 : _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: isScoutingActive
          ? null // Hide bottom nav in active workout tracking mode
          : Container(
              decoration: BoxDecoration(
                color: CyberTheme.background,
                border: Border(
                  top: BorderSide(
                    color: CyberTheme.neonBlue.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: CyberTheme.neonBlue.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: BottomNavigationBar(
                    currentIndex: _currentIndex,
                    type: BottomNavigationBarType.fixed,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    selectedItemColor: CyberTheme.neonBlue,
                    unselectedItemColor: CyberTheme.textSecondary,
                    selectedFontSize: 11,
                    unselectedFontSize: 11,
                    onTap: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    items: [
                      BottomNavigationBarItem(
                        icon: _buildIcon(Icons.map_outlined, Icons.map, 0),
                        label: 'GRID MAP',
                      ),
                      BottomNavigationBarItem(
                        icon: _buildIcon(
                          Icons.leaderboard_outlined,
                          Icons.leaderboard,
                          1,
                        ),
                        label: 'LEADERBOARD',
                      ),
                      BottomNavigationBarItem(
                        icon: _buildIcon(Icons.forum_outlined, Icons.forum, 2),
                        label: 'HUBS',
                      ),
                      BottomNavigationBarItem(
                        icon: _buildIcon(Icons.person_outline, Icons.person, 3),
                        label: 'PROFILE',
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildIcon(IconData unselectedIcon, IconData selectedIcon, int index) {
    final isSelected = _currentIndex == index;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      decoration: BoxDecoration(
        color: isSelected
            ? CyberTheme.neonBlue.withValues(alpha: 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(
        isSelected ? selectedIcon : unselectedIcon,
        color: isSelected ? CyberTheme.neonBlue : CyberTheme.textSecondary,
        size: 24,
      ),
    );
  }
}
