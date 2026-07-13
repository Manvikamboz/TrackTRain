import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/habit.dart';
import '../services/storage_service.dart';
import '../widgets/habit_card.dart';
import 'add_habit_screen.dart';
import 'habit_detail_screen.dart';
import 'museum_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Habit> _habits = [];
  int _exp = 0;
  int _gold = 0;
  String _activeThemeId = 'mountains';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    final habits = await StorageService.loadHabits();
    final exp = await StorageService.getExp();
    final gold = await StorageService.getGold();
    final activeThemeId = await StorageService.getActiveTheme();

    setState(() {
      _habits = habits;
      _exp = exp;
      _gold = gold;
      _activeThemeId = activeThemeId;
      _isLoading = false;
    });
  }

  // Calculate current level from EXP (1000 EXP per level)
  int get _level => (_exp / 1000).floor() + 1;
  int get _expIntoLevel => _exp % 1000;
  double get _levelProgress => _expIntoLevel / 1000.0;

  // Calculate maximum streak across all habits
  int get _maxStreak {
    if (_habits.isEmpty) return 0;
    return _habits.map((h) => h.currentStreak).reduce((a, b) => a > b ? a : b);
  }

  // Calculate total completions logged
  int get _totalCompletions {
    if (_habits.isEmpty) return 0;
    return _habits.map((h) => h.completionHistory.length).reduce((a, b) => a + b);
  }

  // Conductor Titles based on level
  String _getConductorTitle(int level) {
    if (level >= 5) return 'Cyber Rail Chief';
    if (level >= 4) return 'Maglev Superintendent';
    if (level >= 3) return 'Bullet Train Pilot';
    if (level >= 2) return 'Diesel Engineer';
    return 'Steam Conductor';
  }

  Future<void> _launchGitHub() async {
    final Uri url = Uri.parse('https://github.com/Manvikamboz');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // ignore: avoid_print
      print('[TrackTrain] Could not launch $url');
    }
  }

  Widget _buildFooter() {
    return Center(
      child: InkWell(
        onTap: _launchGitHub,
        borderRadius: BorderRadius.circular(8.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Built by ',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12.0,
                ),
              ),
              const Text(
                'Manvi Kamboz',
                style: TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 12.0,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Toggle completion of a habit for today
  void _toggleHabit(Habit habit, bool isCompleted) async {
    final oldLevel = _level;

    setState(() {
      habit.toggleToday();
      
      if (isCompleted) {
        // Complete habit: gain EXP & Gold
        _exp += 100;
        _gold += 50;
        StorageService.addExp(100);
        StorageService.addGold(50);
      } else {
        // Uncomplete habit: lose EXP & Gold
        _exp = (_exp - 100).clamp(0, double.maxFinite.toInt());
        _gold = (_gold - 50).clamp(0, double.maxFinite.toInt());
        // Simple direct override of storage is safer
        _saveDirectStats();
      }
    });

    await StorageService.saveHabits(_habits);

    // Level up check
    final newLevel = _level;
    if (newLevel > oldLevel) {
      _showLevelUpDialog(newLevel);
    }
  }

  void _saveDirectStats() async {
    // Override persistent exp & gold
    final prefs = await SharedPreferences.getInstance();
    // SharedPreferences import since this runs inside storage context
    // but we can call StorageService helper or just write directly here
    await prefs.setInt('track_train_exp', _exp);
    await prefs.setInt('track_train_gold', _gold);
  }

  void _showLevelUpDialog(int newLevel) {
    String unlockedEngine = '';
    String bonusText = '+200 Gold Bonus!';
    _gold += 200;
    StorageService.addGold(200);

    switch (newLevel) {
      case 2:
        unlockedEngine = 'Retro Diesel Engine';
        break;
      case 3:
        unlockedEngine = 'Shinkansen Bullet Engine';
        break;
      case 4:
        unlockedEngine = 'Apex Maglev Engine';
        break;
      case 5:
        unlockedEngine = 'Cyber Rail Engine';
        break;
      default:
        unlockedEngine = 'Custom Depot Upgrades';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2C1A4D), Color(0xFF140D2B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25.0),
              border: Border.all(color: Colors.amber, width: 2.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Celebration Icon
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: const BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.upgrade,
                    color: Colors.black,
                    size: 40.0,
                  ),
                ),
                const SizedBox(height: 20.0),
                const Text(
                  'LEVEL UP!',
                  style: TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.w900,
                    fontSize: 26.0,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 10.0),
                Text(
                  'You have promoted to Level $newLevel!',
                  style: const TextStyle(color: Colors.white, fontSize: 16.0),
                ),
                Text(
                  '"${_getConductorTitle(newLevel)}"',
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontStyle: FontStyle.italic,
                    fontSize: 14.0,
                  ),
                ),
                const SizedBox(height: 20.0),
                const Divider(color: Color(0xFF2E2E3E)),
                const SizedBox(height: 10.0),
                const Text(
                  'REWARDS UNLOCKED:',
                  style: TextStyle(
                    color: Color(0xFF8E8E9F),
                    fontWeight: FontWeight.bold,
                    fontSize: 12.0,
                  ),
                ),
                const SizedBox(height: 8.0),
                if (unlockedEngine.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.train, color: Colors.greenAccent, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        unlockedEngine,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monetization_on, color: Colors.yellow, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      bonusText,
                      style: const TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 30.0),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {}); // refresh gold display
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 12.0),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: const Text(
                      'ALL ABOARD!',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _addHabit(Habit newHabit) async {
    setState(() {
      _habits.add(newHabit);
    });
    await StorageService.saveHabits(_habits);
  }

  void _updateHabit(Habit updatedHabit) async {
    setState(() {
      final index = _habits.indexWhere((h) => h.id == updatedHabit.id);
      if (index != -1) {
        _habits[index] = updatedHabit;
      }
    });
    await StorageService.saveHabits(_habits);
  }

  void _deleteHabit(String habitId) async {
    setState(() {
      _habits.removeWhere((h) => h.id == habitId);
    });
    await StorageService.saveHabits(_habits);
  }

  @override
  Widget build(BuildContext context) {
    // Calculate completions today out of total habits
    final completedCount = _habits.where((h) => h.isCompletedToday).length;
    final totalCount = _habits.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepPurple))
          : CustomScrollView(
              slivers: [
                // 1. Dashboard Header
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.only(top: 60.0, left: 20.0, right: 20.0, bottom: 25.0),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1E1E2E), Color(0xFF0F0F1A)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(30.0),
                        bottomRight: Radius.circular(30.0),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User Profile row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getConductorTitle(_level).toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.cyanAccent,
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                const Text(
                                  'TrackTrain Station',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24.0,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            // Museum / Depot Store Button
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MuseumScreen(
                                      userGold: _gold,
                                      userLevel: _level,
                                      maxStreak: _maxStreak,
                                      totalCompletions: _totalCompletions,
                                      activeThemeId: _activeThemeId,
                                      onThemeChanged: (themeId) {
                                        setState(() {
                                          _activeThemeId = themeId;
                                        });
                                      },
                                      onGoldSpent: (spent) {
                                        setState(() {
                                          _gold -= spent;
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12.0),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2E2E3E),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.grey[800]!),
                                ),
                                child: const Icon(
                                  Icons.warehouse, // Depot warehouse icon
                                  color: Colors.amberAccent,
                                  size: 24.0,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25.0),

                        // Stats Dashboard Box
                        Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFF151522).withOpacity(0.8),
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(color: const Color(0xFF2E2E3E)),
                          ),
                          child: Column(
                            children: [
                              // EXP Progress Bar
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Level $_level',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.0,
                                    ),
                                  ),
                                  Text(
                                    '$_expIntoLevel / 1000 XP',
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 12.0,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8.0),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6.0),
                                child: LinearProgressIndicator(
                                  value: _levelProgress,
                                  backgroundColor: const Color(0xFF2E2E3E),
                                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.deepPurpleAccent),
                                  minHeight: 8.0,
                                ),
                              ),
                              const SizedBox(height: 16.0),
                              
                              // Gold & Departure count row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Gold
                                  Row(
                                    children: [
                                      const Icon(Icons.monetization_on, color: Colors.yellow, size: 20.0),
                                      const SizedBox(width: 6.0),
                                      Text(
                                        '$_gold Gold',
                                        style: const TextStyle(
                                          color: Colors.yellow,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  // Today's ratio
                                  Row(
                                    children: [
                                      const Icon(Icons.train, color: Colors.greenAccent, size: 20.0),
                                      const SizedBox(width: 6.0),
                                      Text(
                                        '$completedCount / $totalCount Trains Boarded',
                                        style: const TextStyle(
                                          color: Colors.greenAccent,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 15.0),
                        // Small motivating text
                        Padding(
                          padding: const EdgeInsets.only(left: 6.0),
                          child: Text(
                            totalCount == 0
                                ? 'No active train lines. Commission your first route!'
                                : completedCount == totalCount
                                    ? 'All trains successfully departed! Outstanding coordination, Chief.'
                                    : 'Keep the steam going! Board remaining trains to keep your streaks alive.',
                            style: const TextStyle(
                              color: Color(0xFF8E8E9F),
                              fontSize: 12.0,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Habits List / Empty State
                _habits.isEmpty
                    ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 40.0),
                            // Custom empty station illustration
                            Container(
                              padding: const EdgeInsets.all(24.0),
                              decoration: BoxDecoration(
                                color: const Color(0xFF151522),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF2E2E3E)),
                              ),
                              child: Icon(
                                Icons.train_outlined,
                                color: Colors.grey[750],
                                size: 80.0,
                              ),
                            ),
                            const SizedBox(height: 20.0),
                            const Text(
                              'Depot is Empty',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.0,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 40.0),
                              child: Text(
                                'Establish your first train line. Completing daily routes links cars to your train to grow your streaks!',
                                style: TextStyle(
                                  color: Color(0xFF8E8E9F),
                                  fontSize: 14.0,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 30.0),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurpleAccent,
                                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 14.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15.0),
                                ),
                              ),
                              icon: const Icon(Icons.add, color: Colors.white),
                              label: const Text(
                                'COMMISSION TRAIN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddHabitScreen(
                                      userLevel: _level,
                                      onSave: _addHabit,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 40.0),
                            _buildFooter(),
                            const SizedBox(height: 30.0),
                          ],
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.only(top: 10.0, bottom: 80.0),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final habit = _habits[index];
                              return HabitCard(
                                habit: habit,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => HabitDetailScreen(
                                        habit: habit,
                                        userLevel: _level,
                                        activeThemeId: _activeThemeId,
                                        onUpdate: _updateHabit,
                                        onDelete: _deleteHabit,
                                      ),
                                    ),
                                  );
                                },
                                onToggleComplete: (isCompleted) {
                                  _toggleHabit(habit, isCompleted);
                                },
                              );
                            },
                            childCount: _habits.length,
                          ),
                        ),
                      ),
                  SliverToBoxAdapter(
                    child: _habits.isEmpty ? const SizedBox.shrink() : Padding(
                      padding: const EdgeInsets.only(top: 10.0, bottom: 40.0),
                      child: _buildFooter(),
                    ),
                  ),
              ],
            ),
      floatingActionButton: _habits.isEmpty
          ? null
          : FloatingActionButton(
              backgroundColor: Colors.deepPurpleAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.0)),
              child: const Icon(Icons.add, color: Colors.white, size: 28.0),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddHabitScreen(
                      userLevel: _level,
                      onSave: _addHabit,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
