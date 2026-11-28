import 'package:flutter/material.dart';

import 'database_helper.dart';

// STATIC: Main function
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DatabaseHelper.instance.database;

  runApp(const StudyPlannerApp());
}

// STATIC: Main application
class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const StudyPlannerScreen(),
    );
  }
}

// LOGIC: Study goals data
class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  // LOGIC: Load saved goals when the screen starts
  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  // LOGIC: Load goals from SQLite
  Future<void> loadGoals() async {
    final savedGoals = await DatabaseHelper.instance.getGoals();

    if (!mounted) return;

    setState(() {
      goals = savedGoals.map((goal) {
        return {
          'id': goal['id'],
          'subject': goal['subject'],
          'hours': goal['hours'],
          'done': goal['done'] == 1,
        };
      }).toList();
    });
  }

  // LOGIC: List of study goals
  List<Map<String, dynamic>> goals = [
    {'subject': 'Mathematics', 'hours': 2, 'done': false},
    {'subject': 'Programming', 'hours': 3, 'done': false},
    {'subject': 'Cyber Security', 'hours': 1, 'done': false},
  ];
  // LOGIC: Calculate total study hours
  int get totalHours {
    return goals.fold(0, (sum, goal) => sum + (goal['hours'] as int));
  }

  // LOGIC: Count completed goals
  int get completedGoals {
    return goals.where((goal) => goal['done'] == true).length;
  }

  // LOGIC: Count remaining goals
  int get remainingGoals {
    return goals.where((goal) => goal['done'] == false).length;
  }

  // LOGIC: Toggle goal completion
  // LOGIC: Toggle completion and update the database
  Future<void> toggleGoal(int index) async {
    final goal = goals[index];

    final updatedGoal = {...goal, 'done': !(goal['done'] as bool)};

    await DatabaseHelper.instance.updateGoal({
      'id': updatedGoal['id'],
      'subject': updatedGoal['subject'],
      'hours': updatedGoal['hours'],
      'done': updatedGoal['done'] ? 1 : 0,
    });

    setState(() {
      goals[index] = updatedGoal;
    });
  }

  // LOGIC: Delete a goal
  // LOGIC: Delete a goal from SQLite and the screen
  Future<void> deleteGoal(int index) async {
    final id = goals[index]['id'];

    await DatabaseHelper.instance.deleteGoal(id);

    setState(() {
      goals.removeAt(index);
    });
  }

  // LOGIC: Open the screen for adding a new goal
  Future<void> openAddGoalScreen() async {
    final newGoal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );

    if (newGoal != null) {
      final id = await DatabaseHelper.instance.insertGoal({
        'subject': newGoal['subject'],
        'hours': newGoal['hours'],
        'done': 0,
      });

      setState(() {
        goals.add({
          'id': id,
          'subject': newGoal['subject'],
          'hours': newGoal['hours'],
          'done': false,
        });
      });
    }
  }

  // STATIC: Build the screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: AppBar
      appBar: AppBar(title: const Text('My Study Planner'), centerTitle: true),

      // STATIC: Main screen content
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: Heading
            const Text(
              'My Study Goals',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            // STATIC: Statistics summary row
            Row(
              children: [
                Expanded(
                  child: StatCard(title: 'Total Hours', value: totalHours),
                ),
                Expanded(
                  child: StatCard(title: 'Completed', value: completedGoals),
                ),
                Expanded(
                  child: StatCard(title: 'Remaining', value: remainingGoals),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // CONNECTION: Display goals from the logic list

            // CONNECTION: Display goals or an empty-list message
            Expanded(
              child: goals.isEmpty
                  ? const Center(
                      child: Text(
                        'No study goals yet. Tap + to add one!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];

                        return Card(
                          child: ListTile(
                            onTap: () {
                              toggleGoal(index);
                            },
                            leading: Checkbox(
                              value: goal['done'],
                              onChanged: (value) {
                                toggleGoal(index);
                              },
                            ),
                            title: Text(
                              goal['subject'],
                              style: TextStyle(
                                decoration: goal['done']
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Text('${goal['hours']} study hours'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                deleteGoal(index);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // STATIC: FloatingActionButton
      floatingActionButton: FloatingActionButton(
        onPressed: openAddGoalScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC: Reusable statistics card
class StatCard extends StatelessWidget {
  final String title;
  final int value;

  const StatCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// STATIC: Screen for adding a new study goal
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  // LOGIC: Text controllers
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController hoursController = TextEditingController();

  // LOGIC: Save a new goal
  void saveGoal() {
    final subject = subjectController.text.trim();
    final hours = int.tryParse(hoursController.text.trim());

    if (subject.isEmpty || hours == null || hours <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a subject and valid study hours.')),
      );
      return;
    }

    Navigator.pop(context, {'subject': subject, 'hours': hours, 'done': false});
  }

  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Study Goal')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Study hours',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: saveGoal, child: const Text('Save Goal')),
          ],
        ),
      ),
    );
  }
}
