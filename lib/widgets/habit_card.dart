import 'package:flutter/material.dart';
import '../models/habit.dart';
import 'train_painter.dart';
import 'confetti_particle.dart';

class HabitCard extends StatefulWidget {
  final Habit habit;
  final VoidCallback onTap;
  final Function(bool isCompleted) onToggleComplete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onTap,
    required this.onToggleComplete,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> with SingleTickerProviderStateMixin {
  bool _burstTrigger = false;
  late AnimationController _cardScaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _cardScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _cardScaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _cardScaleController.dispose();
    super.dispose();
  }

  // Get matching icon for category
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'fitness':
        return Icons.directions_run;
      case 'reading':
        return Icons.menu_book;
      case 'hydration':
        return Icons.local_drink;
      case 'coding':
        return Icons.code;
      case 'mindfulness':
        return Icons.self_improvement;
      default:
        return Icons.star;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool completed = widget.habit.isCompletedToday;
    final Color primaryColor = widget.habit.primaryColor;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => _cardScaleController.forward(),
        onTapUp: (_) => _cardScaleController.reverse(),
        onTapCancel: () => _cardScaleController.reverse(),
        onTap: widget.onTap,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16.0, left: 16.0, right: 16.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1E1E2E).withOpacity(0.9),
                  const Color(0xFF151522).withOpacity(0.9),
                ],
              ),
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(
                color: completed
                    ? primaryColor.withOpacity(0.5)
                    : const Color(0xFF2E2E3E),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: completed
                      ? primaryColor.withOpacity(0.15)
                      : Colors.black.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Upper Row: Category, Title, Action Button
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon Circle
                        Container(
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: primaryColor.withOpacity(0.3),
                              width: 1.0,
                            ),
                          ),
                          child: Icon(
                            _getCategoryIcon(widget.habit.category),
                            color: primaryColor,
                            size: 24.0,
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        
                        // Habit Name & Stats
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.habit.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4.0),
                              Row(
                                children: [
                                  // Streak Badge
                                  Icon(
                                    Icons.whatshot,
                                    color: completed ? Colors.orangeAccent : Colors.grey[500],
                                    size: 14.0,
                                  ),
                                  const SizedBox(width: 4.0),
                                  Text(
                                    '${widget.habit.currentStreak} Day Streak',
                                    style: TextStyle(
                                      color: completed ? Colors.orangeAccent : Colors.grey[400],
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 12.0),
                                  // Total linked cars badge
                                  Icon(
                                    Icons.train,
                                    color: Colors.grey[500],
                                    size: 14.0,
                                  ),
                                  const SizedBox(width: 4.0),
                                  Text(
                                    '${widget.habit.completionHistory.length} Cars',
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 12.0,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Ticket Stamp checkbox wrapper
                        ConfettiBlastWidget(
                          trigger: _burstTrigger,
                          blastColor: primaryColor,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                if (!completed) {
                                  _burstTrigger = true;
                                } else {
                                  _burstTrigger = false;
                                }
                              });
                              widget.onToggleComplete(!completed);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.fastOutSlowIn,
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: completed
                                    ? primaryColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(15.0),
                                border: Border.all(
                                  color: completed
                                      ? primaryColor
                                      : const Color(0xFF4E4E62),
                                  width: 2.0,
                                ),
                                boxShadow: completed
                                    ? [
                                        BoxShadow(
                                          color: primaryColor.withOpacity(0.5),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Center(
                                child: completed
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 26.0,
                                      )
                                    : Text(
                                        'BOARD',
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 9.0,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Lower section: The Train Track Visual
                  Container(
                    height: 70.0,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      border: const Border(
                        top: BorderSide(color: Color(0xFF1E1E2E), width: 1.0),
                      ),
                    ),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      reverse: true, // Engine is drawn at the far right
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      children: [
                        Center(
                          child: TrainWidget(
                            trainType: widget.habit.trainType,
                            themeColor: primaryColor,
                            streak: widget.habit.currentStreak,
                            height: 60.0,
                            isAnimated: completed, // Only animates wheels/smoke if checked today!
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
