import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../widgets/logo_app_bar.dart';
import '../theme/design_tokens.dart';
import '../widgets/weekly_calorie_chart.dart';

class FoodScreen extends StatefulWidget {
  @override
  _FoodScreenState createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  final box = Hive.box('foodBox'); 

  TextEditingController foodController = TextEditingController();
  TextEditingController calorieController = TextEditingController();

  List<Map<String, String>> foods = [];
  DateTime selectedDate = DateTime.now(); 

  @override
  void initState() {
    super.initState();
    loadFoods();
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  void loadFoods() {
    setState(() {
      var savedFoods = box.get('foods', defaultValue: []);
      foods = (savedFoods as List).map((e) {
        var map = Map<String, String>.from(e as Map);
        map['date'] = map['date'] ?? _formatDate(DateTime.now());
        return map;
      }).toList();
    });
  }

  void updateFoods() {
    box.put('foods', foods);
  }

  void addFood() {
    if (foodController.text.isNotEmpty && calorieController.text.isNotEmpty) {
      setState(() {
        foods.add({
          "name": foodController.text,
          "calories": calorieController.text,
          "date": _formatDate(selectedDate),
        });
        foodController.clear();
        calorieController.clear();
      });
      updateFoods();
    }
  }

  void deleteFood(Map<String, String> foodToDelete) {
    setState(() {
      foods.remove(foodToDelete);
    });
    updateFoods();
  }

  void showEditDialog(int originalIndex, Map<String, String> currentFood) {
    final editFoodCtrl = TextEditingController(text: currentFood["name"]);
    final editCalorieCtrl = TextEditingController(text: currentFood["calories"]);

    showDialog(
      context: context,
      builder: (_) => PrecisionDialog(
        title: "EDIT ENTRY",
        children: [
          precisionField(editFoodCtrl, "FOOD NAME"),
          const SizedBox(height: 14),
          precisionField(editCalorieCtrl, "KCAL"),
        ],
        onConfirm: () {
          setState(() {
            foods[originalIndex]["name"] = editFoodCtrl.text;
            foods[originalIndex]["calories"] = editCalorieCtrl.text;
          });
          updateFoods();
          Navigator.pop(context);
        },
      ),
    );
  }

  void changeDate(int days) {
    setState(() {
      selectedDate = selectedDate.add(Duration(days: days));
    });
  }

  int getDailyTotalCalories(List<Map<String, String>> dailyList) {
    int total = 0;
    for (var food in dailyList) {
      total += int.tryParse(food["calories"] ?? "0") ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    String currentDateString = _formatDate(selectedDate);
    List<Map<String, String>> dailyFoods = foods.where((f) => f['date'] == currentDateString).toList();
    int totalKcal = getDailyTotalCalories(dailyFoods);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const LogoAppBar(title: "Food Tracker", showBackButton: false),
      body: Column(
        children: [
          // ── Date Navigator ─────────────────────────────────────────────
          _dateNavigator(currentDateString),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  WeeklyCalorieChart(dailyGoal: 2000),
                  const SizedBox(height: 10),

                  // ── Calorie Metric Card ─────────────────────────────────────
                  _calorieMetricCard(totalKcal),

                  const SizedBox(height: 18),

                  // ── Input Card ──────────────────────────────────────────────
                  _inputCard(),

                  const SizedBox(height: 22),

                  // ── Section Title ───────────────────────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(
                        "LOG ENTRIES (${dailyFoods.length})",
                        style: const TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  // ── Daily Food List (now using custom blocks instead of ListView for simpler scroll) ──
                  ...dailyFoods.asMap().entries.map((entry) {
                    int index = entry.key;
                    var food = entry.value;
                    int originalIndex = foods.indexOf(food);
                    return _foodItem(food, originalIndex, index == dailyFoods.length - 1);
                  }).toList(),

                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateNavigator(String currentDateString) {
    bool isToday = currentDateString == _formatDate(DateTime.now());
    return Container(
      height: 50,
      decoration: const BoxDecoration(
        color: surfaceColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: textSecondary, size: 28),
            onPressed: () => changeDate(-1),
          ),
          Text(
            isToday ? "TODAY'S LOG" : currentDateString.toUpperCase(),
            style: const TextStyle(color: textPrimary, fontSize: 13, letterSpacing: 1.5, fontWeight: FontWeight.w800),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: textSecondary, size: 28),
            onPressed: () => changeDate(1),
          ),
        ],
      ),
    );
  }

  Widget _calorieMetricCard(int total) {
    return precisionCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "TOTAL ENERGY",
                style: TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2.2, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "$total",
                    style: const TextStyle(color: textPrimary, fontSize: 32, fontWeight: FontWeight.w900, height: 1),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    "KCAL",
                    style: TextStyle(color: labelColor, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentDim,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accentColor.withOpacity(0.3)),
            ),
            child: const Icon(Icons.fireplace_rounded, color: accentColor, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _inputCard() {
    return precisionCard(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(flex: 2, child: precisionField(foodController, "FOOD NAME")),
              const SizedBox(width: 16),
              Expanded(flex: 1, child: precisionField(calorieController, "KCAL")),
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
              onPressed: addFood,
              child: const Text("ADD ENTRY", style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _foodItem(Map<String, String> food, int originalIndex, bool isLast) {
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
            decoration: BoxDecoration(color: surface2Color, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.restaurant_menu, color: textSecondary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food["name"]!.toUpperCase(),
                  style: const TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                Text(
                  "${food["calories"]} KCAL",
                  style: const TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: labelColor, size: 18),
            onPressed: () => showEditDialog(originalIndex, food),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: accentColor, size: 18),
            onPressed: () => deleteFood(food),
          ),
        ],
      ),
    );
  }
}
