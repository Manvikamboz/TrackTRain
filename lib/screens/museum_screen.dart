import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class MuseumScreen extends StatefulWidget {
  final int userGold;
  final int userLevel;
  final int maxStreak;
  final int totalCompletions;
  final String activeThemeId;
  final Function(String themeId) onThemeChanged;
  final Function(int spentGold) onGoldSpent;

  const MuseumScreen({
    super.key,
    required this.userGold,
    required this.userLevel,
    required this.maxStreak,
    required this.totalCompletions,
    required this.activeThemeId,
    required this.onThemeChanged,
    required this.onGoldSpent,
  });

  @override
  State<MuseumScreen> createState() => _MuseumScreenState();
}

class _MuseumScreenState extends State<MuseumScreen> {
  late int _gold;
  List<String> _purchasedThemes = ['mountains'];
  late String _activeTheme;

  final List<Map<String, dynamic>> _shopThemes = [
    {
      'id': 'mountains',
      'title': 'Alpine Sunset',
      'desc': 'Deep purple and orange peaks with warm sunset silhouettes.',
      'cost': 0,
      'color': Colors.orangeAccent,
    },
    {
      'id': 'neon_city',
      'title': 'Synthwave City',
      'desc': 'Retro-futuristic skyline under a massive scanline sun.',
      'cost': 500,
      'color': Colors.pinkAccent,
    },
    {
      'id': 'desert',
      'title': 'Starry Desert',
      'desc': 'Quiet sand dunes under a crescent moon and stars.',
      'cost': 1000,
      'color': Colors.amberAccent,
    },
    {
      'id': 'space',
      'title': 'Cosmic Nebula',
      'desc': 'Deep space guides amidst floating planets and starlight.',
      'cost': 2000,
      'color': Colors.cyanAccent,
    },
  ];

  @override
  void initState() {
    super.initState();
    _gold = widget.userGold;
    _activeTheme = widget.activeThemeId;
    _loadPurchasedThemes();
  }

  void _loadPurchasedThemes() async {
    final list = await StorageService.getPurchasedThemes();
    setState(() {
      _purchasedThemes = list;
    });
  }

  void _handleThemeTap(Map<String, dynamic> theme) async {
    final String themeId = theme['id'];
    final int cost = theme['cost'];

    if (_purchasedThemes.contains(themeId)) {
      // Set Active
      await StorageService.setActiveTheme(themeId);
      setState(() {
        _activeTheme = themeId;
      });
      widget.onThemeChanged(themeId);
    } else {
      // Buy Theme
      if (_gold >= cost) {
        final success = await StorageService.spendGold(cost);
        if (success) {
          await StorageService.purchaseTheme(themeId);
          await StorageService.setActiveTheme(themeId);
          
          setState(() {
            _gold -= cost;
            _purchasedThemes.add(themeId);
            _activeTheme = themeId;
          });

          widget.onGoldSpent(cost);
          widget.onThemeChanged(themeId);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF1E1E2E),
              content: Text(
                'Unlocked ${theme['title']} Theme!',
                style: TextStyle(color: theme['color'], fontWeight: FontWeight.bold),
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text('Not enough Gold! Complete more habits to earn money.'),
          ),
        );
      }
    }
  }

  // Check achievement status
  bool _isBadgeUnlocked(String badgeId) {
    switch (badgeId) {
      case 'level_3':
        return widget.userLevel >= 3;
      case 'streak_7':
        return widget.maxStreak >= 7;
      case 'streak_14':
        return widget.maxStreak >= 14;
      case 'streak_30':
        return widget.maxStreak >= 30;
      case 'completions_20':
        return widget.totalCompletions >= 20;
      case 'gold_1000':
        return widget.userGold >= 1000 || _purchasedThemes.length > 1; // indicates gold earned
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> badges = [
      {
        'id': 'level_3',
        'title': 'Locomotive Leader',
        'desc': 'Reach Depot Level 3',
        'req': 'Reach Level 3',
        'icon': Icons.stars,
        'color': Colors.amberAccent,
      },
      {
        'id': 'streak_7',
        'title': 'Steam Power',
        'desc': 'Build a 7-day habit streak',
        'req': '7-Day Streak',
        'icon': Icons.whatshot,
        'color': Colors.orangeAccent,
      },
      {
        'id': 'streak_14',
        'title': 'High Speed Rail',
        'desc': 'Build a 14-day habit streak',
        'req': '14-Day Streak',
        'icon': Icons.speed,
        'color': Colors.cyanAccent,
      },
      {
        'id': 'streak_30',
        'title': 'Hyperloop',
        'desc': 'Build a 30-day habit streak',
        'req': '30-Day Streak',
        'icon': Icons.bolt,
        'color': Colors.pinkAccent,
      },
      {
        'id': 'completions_20',
        'title': 'Grand Station',
        'desc': 'Log 20 total habit completions',
        'req': '20 Completions',
        'icon': Icons.warehouse,
        'color': Colors.greenAccent,
      },
      {
        'id': 'gold_1000',
        'title': 'Gold Tycoon',
        'desc': 'Collect 1,000 Total Gold',
        'req': 'Collect 1000 Gold',
        'icon': Icons.monetization_on,
        'color': Colors.yellow[600]!,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Depot Depot Museum',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        actions: [
          // Gold Display
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                const Icon(Icons.monetization_on, color: Colors.yellow, size: 22.0),
                const SizedBox(width: 6.0),
                Text(
                  '$_gold G',
                  style: const TextStyle(
                    color: Colors.yellow,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          // Header Stats Card
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2C1A4D), Color(0xFF140D2B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: const Color(0xFF4A3575).withOpacity(0.5)),
            ),
            child: Row(
              children: [
                // Level circle
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Colors.deepPurple,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.deepPurpleAccent, blurRadius: 10)
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'Lvl ${widget.userLevel}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DEPOT STATION CHIEF',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18.0,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        'Total Boardings: ${widget.totalCompletions}  •  Max Streak: ${widget.maxStreak} Days',
                        style: const TextStyle(
                          color: Color(0xFFC0C0D0),
                          fontSize: 12.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30.0),

          // SECTION 1: Shop (Depot Themes)
          const Row(
            children: [
              Icon(Icons.shopping_bag, color: Colors.amberAccent, size: 20),
              SizedBox(width: 8),
              Text(
                'DEPOT THEME STORE',
                style: TextStyle(
                  color: Color(0xFF8E8E9F),
                  fontSize: 12.0,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          
          Column(
            children: _shopThemes.map((theme) {
              final String themeId = theme['id'];
              final int cost = theme['cost'];
              final bool isPurchased = _purchasedThemes.contains(themeId);
              final bool isActive = _activeTheme == themeId;
              final Color color = theme['color'];

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF151522),
                    borderRadius: BorderRadius.circular(15.0),
                    border: Border.all(
                      color: isActive
                          ? color
                          : const Color(0xFF2E2E3E),
                      width: isActive ? 2.0 : 1.0,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    title: Text(
                      theme['title'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        theme['desc'],
                        style: const TextStyle(color: Color(0xFF8E8E9F), fontSize: 12.0),
                      ),
                    ),
                    trailing: GestureDetector(
                      onTap: () => _handleThemeTap(theme),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                        decoration: BoxDecoration(
                          color: isActive
                              ? color.withOpacity(0.2)
                              : isPurchased
                                  ? const Color(0xFF2E2E3E)
                                  : Colors.yellow.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10.0),
                          border: Border.all(
                            color: isActive
                                ? color
                                : isPurchased
                                    ? Colors.grey[700]!
                                    : Colors.yellow,
                          ),
                        ),
                        child: Text(
                          isActive
                              ? 'ACTIVE'
                              : isPurchased
                                  ? 'EQUIP'
                                  : '$cost G',
                          style: TextStyle(
                            color: isActive
                                ? color
                                : isPurchased
                                    ? Colors.white
                                    : Colors.yellow,
                            fontWeight: FontWeight.bold,
                            fontSize: 12.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20.0),

          // SECTION 2: Badges (Achievements)
          const Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.amberAccent, size: 20),
              SizedBox(width: 8),
              Text(
                'DEPOT HALL OF FAME',
                style: TextStyle(
                  color: Color(0xFF8E8E9F),
                  fontSize: 12.0,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: badges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.0,
              mainAxisSpacing: 12.0,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final badge = badges[index];
              final bool unlocked = _isBadgeUnlocked(badge['id']);
              final Color color = badge['color'];

              return Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF151522),
                  borderRadius: BorderRadius.circular(18.0),
                  border: Border.all(
                    color: unlocked
                        ? color.withOpacity(0.5)
                        : const Color(0xFF2E2E3E).withOpacity(0.5),
                    width: unlocked ? 1.5 : 1.0,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Badge Icon
                    Container(
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: unlocked
                            ? color.withOpacity(0.15)
                            : Colors.grey.withOpacity(0.05),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        badge['icon'],
                        color: unlocked ? color : Colors.grey[700],
                        size: 32.0,
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    Text(
                      badge['title'],
                      style: TextStyle(
                        color: unlocked ? Colors.white : Colors.grey[600],
                        fontWeight: FontWeight.bold,
                        fontSize: 13.0,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      badge['desc'],
                      style: TextStyle(
                        color: unlocked ? const Color(0xFFC0C0D0) : Colors.grey[750],
                        fontSize: 10.0,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8.0),
                    // Unlock target description
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: unlocked
                            ? color.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6.0),
                      ),
                      child: Text(
                        unlocked ? 'UNLOCKED' : badge['req'],
                        style: TextStyle(
                          color: unlocked ? color : Colors.grey[700],
                          fontSize: 9.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 40.0),
        ],
      ),
    );
  }
}
