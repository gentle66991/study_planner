import 'package:flutter/material.dart';

// STATIC: Main function
void main() {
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
  // LOGIC: List of study goals
  List<Map<String, dynamic>> goals = [
    {'subject': 'Mathematics', 'hours': 2, 'done': false},
    {'subject': 'Programming', 'hours': 3, 'done': false},
    {'subject': 'Cyber Security', 'hours': 1, 'done': false},
  ];

  // LOGIC: Toggle goal completion
  void toggleGoal(int index) {
    setState(() {
      goals[index]['done'] = !goals[index]['done'];
    });
  }

  // LOGIC: Delete a goal
  void deleteGoal(int index) {
    setState(() {
      goals.removeAt(index);
    });
  }

  // LOGIC: Add a sample goal
  void addGoal() {
    setState(() {
      goals.add({'subject': 'Database Systems', 'hours': 2, 'done': false});
    });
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

            // CONNECTION: Display goals from the logic list
            Expanded(
              child: ListView.builder(
                itemCount: goals.length,
                itemBuilder: (context, index) {
                  final goal = goals[index];

                  return Card(
                    child: ListTile(
                      // CONNECTION: Tile tap calls logic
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
        onPressed: addGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}
