import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'eye_exercise_screen.dart';
import '../widgets/logo_app_bar.dart';
import '../theme/design_tokens.dart';

class GymScreen extends StatefulWidget {
  @override
  _GymScreenState createState() => _GymScreenState();
}

class _GymScreenState extends State<GymScreen> {
  final box = Hive.box('gymBox'); 

  TextEditingController exerciseController = TextEditingController();
  TextEditingController setsController = TextEditingController(); 
  TextEditingController repsController = TextEditingController();

  List<Map<String, String>> workouts = [];
  
  int waterGlasses = 0;
  String selectedSession = 'Morning';
  final List<String> sessions = ['Morning', 'Afternoon', 'Evening', 'Late Night'];

  DateTime selectedDate = DateTime.now();
  String? progressImagePath; 

  @override
  void initState() {
    super.initState();
    loadData();
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  void loadData() {
    setState(() {
      var savedWorkouts = box.get('workouts', defaultValue: []);
      workouts = (savedWorkouts as List).map((e) {
        var map = Map<String, String>.from(e as Map);
        map['sets'] = map['sets'] ?? '1';
        map['date'] = map['date'] ?? _formatDate(DateTime.now());
        return map;
      }).toList();
          
      waterGlasses = box.get('water_count', defaultValue: 0);
      progressImagePath = box.get('progress_image_path'); 
    });
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() {
        progressImagePath = image.path;
      });
      box.put('progress_image_path', image.path); 
    }
  }

  void updateWorkouts() {
    box.put('workouts', workouts);
  }

  void drinkWater(int index) {
    setState(() {
      waterGlasses = index + 1; 
    });
    box.put('water_count', waterGlasses);
  }

  void resetWater() {
    setState(() {
      waterGlasses = 0;
    });
    box.put('water_count', 0);
  }

  void addWorkout() {
    if (exerciseController.text.isNotEmpty && repsController.text.isNotEmpty && setsController.text.isNotEmpty) {
      setState(() {
        workouts.add({
          "exercise": exerciseController.text,
          "sets": setsController.text, 
          "reps": repsController.text,
          "session": selectedSession, 
          "date": _formatDate(selectedDate), 
        });
        exerciseController.clear();
        setsController.clear();
        repsController.clear();
      });
      updateWorkouts();
    }
  }

  void deleteWorkout(Map<String, String> workoutToDelete) {
    setState(() {
      workouts.remove(workoutToDelete);
    });
    updateWorkouts();
  }

  void showEditDialog(int originalIndex, Map<String, String> currentWorkout) {
    final editExerciseCtrl = TextEditingController(text: currentWorkout["exercise"]);
    final editSetsCtrl     = TextEditingController(text: currentWorkout["sets"]);
    final editRepsCtrl     = TextEditingController(text: currentWorkout["reps"]);
    String editSession     = currentWorkout["session"] ?? 'Morning';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return PrecisionDialog(
              title: "EDIT WORKOUT",
              children: [
                _dialogDropdown(editSession, (val) => setStateDialog(() => editSession = val)),
                const SizedBox(height: 14),
                precisionField(editExerciseCtrl, "EXERCISE"),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: precisionField(editSetsCtrl, "SETS")),
                    const SizedBox(width: 14),
                    Expanded(child: precisionField(editRepsCtrl, "REPS")),
                  ],
                ),
              ],
              onConfirm: () {
                setState(() {
                  workouts[originalIndex]["exercise"] = editExerciseCtrl.text;
                  workouts[originalIndex]["sets"]     = editSetsCtrl.text;
                  workouts[originalIndex]["reps"]     = editRepsCtrl.text;
                  workouts[originalIndex]["session"]  = editSession;
                });
                updateWorkouts();
                Navigator.pop(context);
              },
            );
          }
        );
      },
    );
  }

  Widget _dialogDropdown(String current, Function(String) onChanged) {
    return DropdownButtonFormField<String>(
      value: current,
      dropdownColor: const Color(0xFF141414),
      style: const TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
      decoration: const InputDecoration(
        labelText: "SESSION",
        labelStyle: TextStyle(color: labelColor, fontSize: 10, letterSpacing: 1.8, fontWeight: FontWeight.bold),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: accentColor, width: 1.5)),
      ),
      items: sessions.map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
      onChanged: (val) => onChanged(val!),
    );
  }

  void changeDate(int days) {
    setState(() {
      selectedDate = selectedDate.add(Duration(days: days));
    });
  }

  @override
  Widget build(BuildContext context) {
    String currentDateString = _formatDate(selectedDate);
    List<Map<String, String>> dailyWorkouts = workouts.where((w) => w['date'] == currentDateString).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: LogoAppBar(
        title: "Gym & Health",
        showBackButton: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: textPrimary),
            tooltip: "Reset Water",
            onPressed: resetWater,
          )
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _progressPhotoHeader(),
                  const SizedBox(height: 18),
                  _waterTrackerCard(),
                  const SizedBox(height: 18),
                  _eyeExerciseCta(),
                  const SizedBox(height: 18),
                  _weeklyActivityCard(),
                  const SizedBox(height: 22),
                  _workoutInputCard(),
                  const SizedBox(height: 25),
                  _historyDateNavigator(currentDateString),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  var workout = dailyWorkouts[index];
                  int originalIndex = workouts.indexOf(workout); 
                  return _workoutLogItem(workout, originalIndex, index == dailyWorkouts.length - 1);
                },
                childCount: dailyWorkouts.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 60)), 
        ],
      ),
    );
  }

  Widget _progressPhotoHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: GestureDetector(
          onTap: pickImage,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: accentColor, width: 2),
              color: surfaceColor,
            ),
            child: progressImagePath != null 
              ? ClipOval(
                  child: kIsWeb
                    ? Image.network(progressImagePath!, fit: BoxFit.cover)
                    : Image.file(File(progressImagePath!), fit: BoxFit.cover),
                )
              : const Icon(Icons.add_a_photo_outlined, color: textSecondary, size: 32),
          ),
        ),
      ),
    );
  }

  Widget _waterTrackerCard() {
    return precisionCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "DAILY HYDRATION",
                style: TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2.2, fontWeight: FontWeight.w600),
              ),
              Text(
                "$waterGlasses/8 GLASSES",
                style: const TextStyle(color: Color(0xFF5B9BD5), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(8, (index) {
              bool active = index < waterGlasses;
              return GestureDetector(
                onTap: () => drinkWater(index),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFF132A3A) : surface2Color,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: active ? const Color(0xFF5B9BD5).withOpacity(0.5) : borderColor),
                  ),
                  child: Icon(
                    Icons.water_drop_rounded,
                    color: active ? const Color(0xFF5B9BD5) : labelColor,
                    size: 16,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _eyeExerciseCta() {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EyeExerciseScreen())),
      child: precisionCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF132A3A), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.remove_red_eye_outlined, color: Color(0xFF5B9BD5), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("EYE WELLNESS", style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  Text("Take a 5-minute vision break.", style: TextStyle(color: labelColor, fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: labelColor, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _weeklyActivityCard() {
    return precisionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "WORKOUT CONSISTENCY",
            style: TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2.2, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          _buildWeeklyChart(),
        ],
      ),
    );
  }

  Widget _workoutInputCard() {
    return precisionCard(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        children: [
          _dialogDropdown(selectedSession, (val) => setState(() => selectedSession = val)),
          const SizedBox(height: 14),
          precisionField(exerciseController, "EXERCISE NAME"),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: precisionField(setsController, "SETS")),
              const SizedBox(width: 14),
              Expanded(child: precisionField(repsController, "REPS")),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: addWorkout,
              child: const Text("SAVE WORKOUT", style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyDateNavigator(String currentDateString) {
    bool isToday = currentDateString == _formatDate(DateTime.now());
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "HISTORY: ${isToday ? "TODAY" : currentDateString.toUpperCase()}",
          style: const TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2.5, fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: textSecondary, size: 20),
              onPressed: () => changeDate(-1),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: textSecondary, size: 20),
              onPressed: () => changeDate(1),
            ),
          ],
        ),
      ],
    );
  }

  Widget _workoutLogItem(Map<String, String> workout, int originalIndex, bool isLast) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: accentDim, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.fitness_center, color: accentColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout["exercise"]!.toUpperCase(),
                  style: const TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                Text(
                  "${workout["session"]} • ${workout["sets"]} Sets • ${workout["reps"]} Reps",
                  style: const TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: labelColor, size: 18),
            onPressed: () => showEditDialog(originalIndex, workout),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: accentColor, size: 18),
            onPressed: () => deleteWorkout(workout),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    List<int> weeklyData = [];
    int maxWorkouts = 1; 

    for (int i = 6; i >= 0; i--) {
      String dateStr = _formatDate(DateTime.now().subtract(Duration(days: i)));
      int count = workouts.where((w) => w['date'] == dateStr).length;
      weeklyData.add(count);
      if (count > maxWorkouts) maxWorkouts = count;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (index) {
        double barHeight = (weeklyData[index] / maxWorkouts) * 60.0;
        if (barHeight == 0) barHeight = 4.0; 

        bool isToday = index == 6;
        return Column(
          children: [
            Container(
              width: 14,
              height: barHeight,
              decoration: BoxDecoration(
                color: isToday ? accentColor : borderColor, 
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isToday ? "T" : "${index - 6}", 
              style: TextStyle(
                color: isToday ? textPrimary : labelColor, 
                fontSize: 10, 
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal
              ),
            )
          ],
        );
      }),
    );
  }
}
