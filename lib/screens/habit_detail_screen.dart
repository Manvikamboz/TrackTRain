import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../widgets/train_painter.dart';
import '../widgets/theme_background.dart';
import 'package:intl/intl.dart';

class HabitDetailScreen extends StatefulWidget {
  final Habit habit;
  final int userLevel;
  final String activeThemeId;
  final Function(Habit updatedHabit) onUpdate;
  final Function(String habitId) onDelete;

  const HabitDetailScreen({
    super.key,
    required this.habit,
    required this.userLevel,
    required this.activeThemeId,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  late Habit _habit;
  late TrainType _selectedTrainType;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _habit = widget.habit;
    _selectedTrainType = _habit.trainType;
    
    // Auto Scroll the train to the right to see the engine initially
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  int _getRequiredLevel(TrainType type) {
    switch (type) {
      case TrainType.steam:
        return 1;
      case TrainType.diesel:
        return 2;
      case TrainType.bullet:
        return 3;
      case TrainType.maglev:
        return 4;
      case TrainType.cyberpunk:
        return 5;
    }
  }

  void _toggleDay(DateTime date) {
    setState(() {
      final normalized = Habit.normalizeDate(date);
      if (_habit.isCompletedOn(normalized)) {
        _habit.completionHistory.removeWhere((d) => Habit.normalizeDate(d).isAtSameMomentAs(normalized));
      } else {
        _habit.completionHistory.add(normalized);
      }
      _habit.recalculateStreak();
    });
    widget.onUpdate(_habit);
  }

  void _changeTrainType(TrainType type) {
    if (widget.userLevel >= _getRequiredLevel(type)) {
      setState(() {
        _selectedTrainType = type;
        // Construct a new Habit instance to trigger widget rebuilds cleanly
        _habit = Habit(
          id: _habit.id,
          title: _habit.title,
          description: _habit.description,
          category: _habit.category,
          primaryColor: _habit.primaryColor,
          trainType: type,
          frequency: _habit.frequency,
          reminderTime: _habit.reminderTime,
          createdAt: _habit.createdAt,
          completionHistory: _habit.completionHistory,
          currentStreak: _habit.currentStreak,
          bestStreak: _habit.bestStreak,
          lastCompletedDate: _habit.lastCompletedDate,
        );
      });
      widget.onUpdate(_habit);
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E2E),
          title: const Text('Decommission Route?', style: TextStyle(color: Colors.white)),
          content: Text(
            'Are you sure you want to delete the "${_habit.title}" line? All completed train cars and streak progress will be permanently lost.',
            style: const TextStyle(color: Color(0xFFC0C0D0)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () {
                Navigator.pop(context); // Close dialog
                widget.onDelete(_habit.id);
                Navigator.pop(context); // Return to home
              },
              child: const Text('DECOMMISSION', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = _habit.primaryColor;
    
    // We display the last 30 days in the calendar grid
    final List<DateTime> last30Days = List.generate(30, (index) {
      return DateTime.now().subtract(Duration(days: 29 - index));
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: CustomScrollView(
        slivers: [
          // Collapsible AppBar with Theme Background and Animated Train!
          SliverAppBar(
            expandedHeight: 220.0,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF151522),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: _confirmDelete,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _habit.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                  shadows: [
                    Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4),
                  ],
                ),
              ),
              background: ThemeBackground(
                themeId: widget.activeThemeId,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const SizedBox(height: 50),
                    // Large Animated Train track view
                    Expanded(
                      child: Container(
                        alignment: Alignment.bottomCenter,
                        padding: const EdgeInsets.only(bottom: 25.0),
                        child: ListView(
                          controller: _scrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          children: [
                            Container(
                              alignment: Alignment.bottomCenter,
                              padding: const EdgeInsets.symmetric(horizontal: 40.0),
                              child: TrainWidget(
                                trainType: _selectedTrainType,
                                themeColor: primaryColor,
                                streak: _habit.currentStreak,
                                height: 80.0,
                                isAnimated: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Body Content
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Detail Card / Description
                    if (_habit.description.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151522),
                        borderRadius: BorderRadius.circular(15.0),
                        border: Border.all(color: const Color(0xFF2E2E3E)),
                      ),
                      child: Text(
                        _habit.description,
                        style: const TextStyle(color: Color(0xFFC0C0D0), fontSize: 14.0),
                      ),
                    ),
                    const SizedBox(height: 25.0),
                  ],

                  // 1. Interactive Calendar View (Time Travel)
                  const Row(
                    children: [
                      Icon(Icons.calendar_month, color: Colors.amberAccent, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'LOG DEPARTURES (LAST 30 DAYS)',
                        style: TextStyle(
                          color: Color(0xFF8E8E9F),
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Forgot a day? Tap to retroactively board or cancel departures.',
                    style: TextStyle(color: Color(0xFF6E6E7F), fontSize: 11.0),
                  ),
                  const SizedBox(height: 14.0),
                  
                  // Grid of days
                  Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151522),
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(color: const Color(0xFF2E2E3E)),
                    ),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: last30Days.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 10.0,
                        crossAxisSpacing: 10.0,
                      ),
                      itemBuilder: (context, index) {
                        final date = last30Days[index];
                        final bool isCompleted = _habit.isCompletedOn(date);
                        final bool isToday = Habit.normalizeDate(date)
                            .isAtSameMomentAs(Habit.normalizeDate(DateTime.now()));
                        
                        return GestureDetector(
                          onTap: () => _toggleDay(date),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isCompleted
                                  ? primaryColor.withOpacity(0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(
                                color: isCompleted
                                    ? primaryColor
                                    : isToday
                                        ? Colors.white.withOpacity(0.5)
                                        : const Color(0xFF2E2E3E),
                                width: isCompleted || isToday ? 1.5 : 1.0,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('d').format(date),
                                  style: TextStyle(
                                    color: isCompleted
                                        ? Colors.white
                                        : isToday
                                            ? Colors.white.withOpacity(0.9)
                                            : Colors.grey[600],
                                    fontSize: 12.0,
                                    fontWeight: isCompleted || isToday
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                const SizedBox(height: 2.0),
                                Text(
                                  DateFormat('E').format(date)[0], // M, T, W...
                                  style: TextStyle(
                                    color: isCompleted
                                        ? primaryColor
                                        : Colors.grey[700],
                                    fontSize: 9.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 25.0),

                  // 2. Swapper for locomotive model
                  const Row(
                    children: [
                      Icon(Icons.dashboard_customize, color: Colors.amberAccent, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'SWAP LOCOMOTIVE',
                        style: TextStyle(
                          color: Color(0xFF8E8E9F),
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  SizedBox(
                    height: 80.0,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: TrainType.values.length,
                      itemBuilder: (context, index) {
                        final type = TrainType.values[index];
                        final int reqLvl = _getRequiredLevel(type);
                        final bool isUnlocked = widget.userLevel >= reqLvl;
                        final bool isSelected = _selectedTrainType == type;

                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: GestureDetector(
                            onTap: () => isUnlocked ? _changeTrainType(type) : null,
                            child: Container(
                              width: 140,
                              padding: const EdgeInsets.all(10.0),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryColor.withOpacity(0.15)
                                    : const Color(0xFF151522),
                                borderRadius: BorderRadius.circular(15.0),
                                border: Border.all(
                                  color: isSelected
                                      ? primaryColor
                                      : isUnlocked
                                          ? const Color(0xFF2E2E3E)
                                          : const Color(0xFF2E2E3E).withOpacity(0.5),
                                  width: isSelected ? 2.0 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isUnlocked ? Icons.train : Icons.lock,
                                    color: isSelected
                                        ? primaryColor
                                        : isUnlocked
                                            ? Colors.grey[400]
                                            : Colors.grey[700],
                                    size: 20.0,
                                  ),
                                  const SizedBox(width: 8.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          type.name.split(' ').last, // Just last word (Steam, Diesel, etc.)
                                          style: TextStyle(
                                            color: isUnlocked ? Colors.white : Colors.grey[600],
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12.0,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2.0),
                                        Text(
                                          isUnlocked ? 'Select' : 'Lvl $reqLvl',
                                          style: TextStyle(
                                            color: isSelected
                                                ? primaryColor
                                                : Colors.grey[600],
                                            fontSize: 10.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 25.0),

                  // 3. Stats Section
                  const Row(
                    children: [
                      Icon(Icons.bar_chart, color: Colors.amberAccent, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'METRICS & ARCHIVE',
                        style: TextStyle(
                          color: Color(0xFF8E8E9F),
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  
                  // Grid of statistics cards
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    childAspectRatio: 1.6,
                    children: [
                      _buildStatCard(
                        'Active Streak',
                        '${_habit.currentStreak} Days',
                        Icons.whatshot,
                        Colors.orangeAccent,
                      ),
                      _buildStatCard(
                        'Record Streak',
                        '${_habit.bestStreak} Days',
                        Icons.emoji_events,
                        Colors.yellow[700]!,
                      ),
                      _buildStatCard(
                        'Total Boardings',
                        '${_habit.completionHistory.length} Times',
                        Icons.airline_seat_recline_normal,
                        Colors.cyanAccent,
                      ),
                      _buildStatCard(
                        'Route Type',
                        _habit.frequency.toUpperCase(),
                        Icons.alt_route,
                        Colors.greenAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 50.0),
                ],
              ),
            ),
          ]),
        ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: const Color(0xFF151522),
        borderRadius: BorderRadius.circular(15.0),
        border: Border.all(color: const Color(0xFF2E2E3E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16.0),
              const SizedBox(width: 6.0),
              Text(
                label,
                style: const TextStyle(color: Color(0xFF8E8E9F), fontSize: 11.0),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
