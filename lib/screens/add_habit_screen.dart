import 'package:flutter/material.dart';
import '../models/habit.dart';

class AddHabitScreen extends StatefulWidget {
  final int userLevel;
  final Function(Habit newHabit) onSave;

  const AddHabitScreen({
    super.key,
    required this.userLevel,
    required this.onSave,
  });

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _selectedCategory = 'fitness';
  Color _selectedColor = const Color(0xFFFF5252);
  TrainType _selectedTrainType = TrainType.steam;
  String _selectedFrequency = 'daily';
  TimeOfDay? _selectedTime;

  // Preset habit trains for quick start
  final List<Map<String, dynamic>> _presets = [
    {
      'title': 'Workout Express',
      'desc': 'Daily physical training and fitness.',
      'category': 'fitness',
      'color': const Color(0xFFFF5252), // Red
      'trainType': TrainType.steam,
    },
    {
      'title': 'Reading Rail',
      'desc': 'Read books, articles, or documentation.',
      'category': 'reading',
      'color': const Color(0xFF7C4DFF), // Violet
      'trainType': TrainType.steam,
    },
    {
      'title': 'Hydration Line',
      'desc': 'Drink 3L of water daily.',
      'category': 'hydration',
      'color': const Color(0xFF00E5FF), // Cyan
      'trainType': TrainType.steam,
    },
    {
      'title': 'Code Shuttle',
      'desc': 'Practice coding, algorithms, or project building.',
      'category': 'coding',
      'color': const Color(0xFF00E676), // Green
      'trainType': TrainType.steam,
    },
    {
      'title': 'Zen Transit',
      'desc': 'Meditate, deep breathe, or reflect.',
      'category': 'mindfulness',
      'color': const Color(0xFFFFD700), // Gold
      'trainType': TrainType.steam,
    },
  ];

  final List<Map<String, dynamic>> _colorPalette = [
    {'name': 'Sunset Glow', 'color': const Color(0xFFFF5252)},
    {'name': 'Ocean Wave', 'color': const Color(0xFF00E5FF)},
    {'name': 'Cyber Neon', 'color': const Color(0xFF00E676)},
    {'name': 'Laser Pink', 'color': const Color(0xFFFF007F)},
    {'name': 'Electric Violet', 'color': const Color(0xFF7C4DFF)},
    {'name': 'Gold Express', 'color': const Color(0xFFFFD700)},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _applyPreset(Map<String, dynamic> preset) {
    setState(() {
      _titleController.text = preset['title'];
      _descController.text = preset['desc'];
      _selectedCategory = preset['category'];
      _selectedColor = preset['color'];
      
      // Auto-unlock logic check for preset train types
      final TrainType pType = preset['trainType'];
      if (widget.userLevel >= _getRequiredLevel(pType)) {
        _selectedTrainType = pType;
      } else {
        _selectedTrainType = TrainType.steam; // Fallback to steam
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

  void _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: _selectedColor,
              onPrimary: Colors.black,
              surface: const Color(0xFF1E1E2E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final habit = Habit(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descController.text,
        category: _selectedCategory,
        primaryColor: _selectedColor,
        trainType: _selectedTrainType,
        frequency: _selectedFrequency,
        reminderTime: _selectedTime,
        createdAt: DateTime.now(),
      );
      widget.onSave(habit);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'Commission a Train',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            // 1. Presets Horizontal Row
            const Text(
              'CHOOSE A ROUTE PRESET',
              style: TextStyle(
                color: Color(0xFF8E8E9F),
                fontSize: 12.0,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 10.0),
            SizedBox(
              height: 48.0,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _presets.length,
                itemBuilder: (context, index) {
                  final preset = _presets[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 10.0),
                    child: ActionChip(
                      backgroundColor: const Color(0xFF1E1E2E),
                      side: const BorderSide(color: Color(0xFF2E2E3E)),
                      label: Text(
                        preset['title'],
                        style: const TextStyle(color: Colors.white),
                      ),
                      onPressed: () => _applyPreset(preset),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 25.0),

            // 2. Custom Title Input
            TextFormField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'TRAIN LINE NAME',
                labelStyle: const TextStyle(color: Color(0xFF8E8E9F), fontSize: 12.0, fontWeight: FontWeight.bold),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.0),
                  borderSide: const BorderSide(color: Color(0xFF2E2E3E)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.0),
                  borderSide: BorderSide(color: _selectedColor),
                ),
                filled: true,
                fillColor: const Color(0xFF151522),
              ),
              validator: (val) => (val == null || val.isEmpty) ? 'Please enter a route name' : null,
            ),
            const SizedBox(height: 20.0),

            // 3. Custom Description Input
            TextFormField(
              controller: _descController,
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'MISSION DETAILS (OPTIONAL)',
                labelStyle: const TextStyle(color: Color(0xFF8E8E9F), fontSize: 12.0, fontWeight: FontWeight.bold),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.0),
                  borderSide: const BorderSide(color: Color(0xFF2E2E3E)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.0),
                  borderSide: BorderSide(color: _selectedColor),
                ),
                filled: true,
                fillColor: const Color(0xFF151522),
              ),
            ),
            const SizedBox(height: 25.0),

            // 4. Category Dropdown
            const Text(
              'CATEGORY',
              style: TextStyle(
                color: Color(0xFF8E8E9F),
                fontSize: 12.0,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 10.0),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              decoration: BoxDecoration(
                color: const Color(0xFF151522),
                borderRadius: BorderRadius.circular(15.0),
                border: Border.all(color: const Color(0xFF2E2E3E)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  dropdownColor: const Color(0xFF1E1E2E),
                  value: _selectedCategory,
                  style: const TextStyle(color: Colors.white, fontSize: 16.0),
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'fitness', child: Text('🏋️  Fitness Express')),
                    DropdownMenuItem(value: 'reading', child: Text('📚  Reading Rail')),
                    DropdownMenuItem(value: 'hydration', child: Text('💧  Hydration Line')),
                    DropdownMenuItem(value: 'coding', child: Text('💻  Code Shuttle')),
                    DropdownMenuItem(value: 'mindfulness', child: Text('🧘  Zen Transit')),
                    DropdownMenuItem(value: 'custom', child: Text('⭐  Custom Cargo')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedCategory = val;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 25.0),

            // 5. Colors Palette Selector
            const Text(
              'LINE COLORS',
              style: TextStyle(
                color: Color(0xFF8E8E9F),
                fontSize: 12.0,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 10.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _colorPalette.map((cp) {
                final Color color = cp['color'];
                final bool isSelected = _selectedColor == color;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 44.0,
                    height: 44.0,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.transparent,
                        width: 3.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: color.withOpacity(0.6),
                                blurRadius: 10,
                                spreadRadius: 2,
                              )
                            ]
                          : [],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 25.0),

            // 6. Train Type (Engine) Selector - Locked based on user level!
            const Text(
              'LOCOMOTIVE MODEL',
              style: TextStyle(
                color: Color(0xFF8E8E9F),
                fontSize: 12.0,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 10.0),
            Column(
              children: TrainType.values.map((type) {
                final int reqLvl = _getRequiredLevel(type);
                final bool isUnlocked = widget.userLevel >= reqLvl;
                final bool isSelected = _selectedTrainType == type;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _selectedColor.withOpacity(0.1)
                          : const Color(0xFF151522),
                      borderRadius: BorderRadius.circular(15.0),
                      border: Border.all(
                        color: isSelected
                            ? _selectedColor
                            : isUnlocked
                                ? const Color(0xFF2E2E3E)
                                : const Color(0xFF2E2E3E).withOpacity(0.5),
                        width: isSelected ? 2.0 : 1.0,
                      ),
                    ),
                    child: ListTile(
                      enabled: isUnlocked,
                      leading: Icon(
                        isUnlocked ? Icons.train : Icons.lock,
                        color: isSelected
                            ? _selectedColor
                            : isUnlocked
                                ? Colors.grey[400]
                                : Colors.grey[600],
                      ),
                      title: Text(
                        type.name,
                        style: TextStyle(
                          color: isUnlocked ? Colors.white : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        isUnlocked
                            ? type.description
                            : 'Unlocks at Level $reqLvl (Build streaks & board trains!)',
                        style: TextStyle(
                          color: isUnlocked ? Colors.grey[400] : Colors.grey[700],
                          fontSize: 11.0,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.radio_button_checked, color: _selectedColor)
                          : isUnlocked
                              ? const Icon(Icons.radio_button_off, color: Colors.grey)
                              : null,
                      onTap: () {
                        if (isUnlocked) {
                          setState(() => _selectedTrainType = type);
                        }
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 25.0),

            // 7. Frequency & Reminders
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FREQUENCY',
                        style: TextStyle(
                          color: Color(0xFF8E8E9F),
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF151522),
                          borderRadius: BorderRadius.circular(15.0),
                          border: Border.all(color: const Color(0xFF2E2E3E)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            dropdownColor: const Color(0xFF1E1E2E),
                            value: _selectedFrequency,
                            style: const TextStyle(color: Colors.white, fontSize: 14.0),
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(value: 'daily', child: Text('Daily')),
                              DropdownMenuItem(value: 'weekdays', child: Text('Weekdays')),
                              DropdownMenuItem(value: 'weekends', child: Text('Weekends')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedFrequency = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DEPARTURE SIGNAL',
                        style: TextStyle(
                          color: Color(0xFF8E8E9F),
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      GestureDetector(
                        onTap: _selectTime,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFF151522),
                            borderRadius: BorderRadius.circular(15.0),
                            border: Border.all(color: const Color(0xFF2E2E3E)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedTime != null
                                    ? _selectedTime!.format(context)
                                    : 'Set Time',
                                style: const TextStyle(color: Colors.white),
                              ),
                              Icon(Icons.access_time, color: _selectedColor),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40.0),

            // 8. Submit button
            GestureDetector(
              onTap: _submitForm,
              child: Container(
                padding: const EdgeInsets.all(18.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _selectedColor,
                      _selectedColor.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15.0),
                  boxShadow: [
                    BoxShadow(
                      color: _selectedColor.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: const Center(
                  child: Text(
                    'COMMISSION ROUTE',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50.0),
          ],
        ),
      ),
    );
  }
}
