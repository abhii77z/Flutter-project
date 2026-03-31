// widgets/daily_quote_widget.dart
//
// Drop-in motivational quote widget for Daily Tracker.
// • Picks a new quote automatically each calendar day.
// • Persists today's quote in SharedPreferences — no flicker on hot-reload.
// • Zero extra packages needed (SharedPreferences already in your pubspec).
// • Fits your red/black theme out of the box.
//
// ─── USAGE ────────────────────────────────────────────────────────────────────
//
//   Import and drop inside any Column / ListView:
//
//     import '../widgets/daily_quote_widget.dart';
//     ...
//     const DailyQuoteWidget(),
//
// ─── HOW IT WORKS ─────────────────────────────────────────────────────────────
//
//   1. On first build it checks SharedPreferences for a stored date string.
//   2. If the stored date == today  → show the stored quote (same quote all day).
//   3. If the stored date != today  → pick a new quote using (dayOfYear % total)
//      as the index, then save both the quote and today's date.
//   4. The quote list is purely local — no network call needed.
//
// ──────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Quote data ─────────────────────────────────────────────────────────────────

const List<Map<String, String>> _quotes = [
  {'text': 'The body achieves what the mind believes.', 'author': 'Unknown'},
  {'text': 'Push yourself because no one else is going to do it for you.', 'author': 'Unknown'},
  {'text': 'Success starts with self-discipline.', 'author': 'Unknown'},
  {'text': 'Your health is an investment, not an expense.', 'author': 'Unknown'},
  {'text': 'Take care of your body. It\'s the only place you have to live.', 'author': 'Jim Rohn'},
  {'text': 'The secret of getting ahead is getting started.', 'author': 'Mark Twain'},
  {'text': 'Don\'t wish for it. Work for it.', 'author': 'Unknown'},
  {'text': 'Strive for progress, not perfection.', 'author': 'Unknown'},
  {'text': 'The only bad workout is the one that didn\'t happen.', 'author': 'Unknown'},
  {'text': 'Small steps every day lead to big results.', 'author': 'Unknown'},
  {'text': 'Your only limit is you.', 'author': 'Unknown'},
  {'text': 'Eat well, move often, sleep deeply.', 'author': 'Unknown'},
  {'text': 'Discipline is choosing between what you want now and what you want most.', 'author': 'Abraham Lincoln'},
  {'text': 'The pain you feel today will be the strength you feel tomorrow.', 'author': 'Unknown'},
  {'text': 'Energy and persistence conquer all things.', 'author': 'Benjamin Franklin'},
  {'text': 'Wake up with determination. Go to bed with satisfaction.', 'author': 'Unknown'},
  {'text': 'It always seems impossible until it\'s done.', 'author': 'Nelson Mandela'},
  {'text': 'You don\'t have to be great to start, but you have to start to be great.', 'author': 'Zig Ziglar'},
  {'text': 'Believe you can and you\'re halfway there.', 'author': 'Theodore Roosevelt'},
  {'text': 'Fall in love with taking care of yourself — mind, body, spirit.', 'author': 'Unknown'},
  {'text': 'One day or day one. You decide.', 'author': 'Unknown'},
  {'text': 'Consistency is what transforms average into excellence.', 'author': 'Unknown'},
  {'text': 'Do something today that your future self will thank you for.', 'author': 'Sean Patrick Flanery'},
  {'text': 'Fitness is not about being better than someone else. It\'s about being better than you used to be.', 'author': 'Khloe Kardashian'},
  {'text': 'The difference between try and triumph is a little umph.', 'author': 'Marvin Phillips'},
  {'text': 'Train insane or remain the same.', 'author': 'Unknown'},
  {'text': 'You are what you eat. So don\'t be fast, cheap, easy or fake.', 'author': 'Unknown'},
  {'text': 'A healthy outside starts from the inside.', 'author': 'Robert Urich'},
  {'text': 'Strength does not come from the body. It comes from the will of the soul.', 'author': 'Gandhi'},
  {'text': 'Make yourself a priority. At the end of the day, you\'re your longest commitment.', 'author': 'Unknown'},
];

// ── SharedPreferences keys ─────────────────────────────────────────────────────

const _kQuoteText   = 'dailyQuote_text';
const _kQuoteAuthor = 'dailyQuote_author';
const _kQuoteDate   = 'dailyQuote_date';   // stored as 'yyyy-MM-dd'

// ── Widget ─────────────────────────────────────────────────────────────────────

class DailyQuoteWidget extends StatefulWidget {
  const DailyQuoteWidget({super.key});

  @override
  State<DailyQuoteWidget> createState() => _DailyQuoteWidgetState();
}

class _DailyQuoteWidgetState extends State<DailyQuoteWidget>
    with SingleTickerProviderStateMixin {
  String _text   = '';
  String _author = '';
  bool   _loaded = false;

  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _loadQuote();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── Core logic ───────────────────────────────────────────────────────────────

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}'
           '-${now.day.toString().padLeft(2, '0')}';
  }

  /// Returns the day-of-year (1–366) used as the quote selector seed.
  int _dayOfYear(DateTime d) {
    return d.difference(DateTime(d.year, 1, 1)).inDays;
  }

  Future<void> _loadQuote() async {
    final prefs    = await SharedPreferences.getInstance();
    final today    = _todayKey();
    final stored   = prefs.getString(_kQuoteDate);

    String text, author;

    if (stored == today) {
      // Same day — reuse stored quote so it doesn't flicker on rebuild.
      text   = prefs.getString(_kQuoteText)   ?? _quotes[0]['text']!;
      author = prefs.getString(_kQuoteAuthor) ?? _quotes[0]['author']!;
    } else {
      // New day — pick deterministically by day-of-year so every user
      // sees the same quote on the same day, and it cycles through the list.
      final index = _dayOfYear(DateTime.now()) % _quotes.length;
      text   = _quotes[index]['text']!;
      author = _quotes[index]['author']!;

      await prefs.setString(_kQuoteText,   text);
      await prefs.setString(_kQuoteAuthor, author);
      await prefs.setString(_kQuoteDate,   today);
    }

    if (mounted) {
      setState(() {
        _text   = text;
        _author = author;
        _loaded = true;
      });
      _fadeCtrl.forward();
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      // Thin placeholder so layout doesn't jump when quote loads.
      return const SizedBox(
        height: 90,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.redAccent,
            ),
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.redAccent.withOpacity(0.35),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                const Icon(Icons.format_quote_rounded,
                    color: Colors.redAccent, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Quote of the day',
                  style: TextStyle(
                    color: Colors.redAccent.shade100,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Quote text
            Text(
              '"$_text"',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontStyle: FontStyle.italic,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            // Author
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '— $_author',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}