import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../widgets/logo_app_bar.dart';
import '../theme/design_tokens.dart';

// ── Exercise model ─────────────────────────────────────────────────────────────

enum ExerciseType { countdown, focusShift, roll, directional }

class EyeExercise {
  final String name;
  final String subtitle;
  final String instruction;
  final int durationSeconds;
  final ExerciseType type;
  final Color color;
  final IconData icon;

  const EyeExercise({
    required this.name,
    required this.subtitle,
    required this.instruction,
    required this.durationSeconds,
    required this.type,
    required this.color,
    required this.icon,
  });
}

const List<EyeExercise> _exercises = [
  EyeExercise(
    name: '20-20-20 RULE',
    subtitle: 'REST YOUR EYES',
    instruction:
        'LOOK AT SOMETHING 20 FEET (6 M) AWAY FOR 20 SECONDS.\nRELAX YOUR EYE MUSCLES COMPLETELY.',
    durationSeconds: 20,
    type: ExerciseType.countdown,
    color: Color(0xFF5B9BD5),
    icon: Icons.remove_red_eye_outlined,
  ),
  EyeExercise(
    name: 'FOCUS SHIFT',
    subtitle: 'NEAR → FAR',
    instruction:
        'FOLLOW THE DOT AS IT SHIFTS NEAR AND FAR.\nLET YOUR FOCUS ADJUST NATURALLY — DO NOT FORCE IT.',
    durationSeconds: 15,
    type: ExerciseType.focusShift,
    color: Color(0xFF2ECC71),
    icon: Icons.center_focus_weak_outlined,
  ),
  EyeExercise(
    name: 'EYE ROLL',
    subtitle: 'FULL ROTATION',
    instruction:
        'FOLLOW THE DOT IN A SLOW FULL CIRCLE.\n3 TIMES CLOCKWISE, THEN 3 COUNTER-CLOCKWISE.',
    durationSeconds: 18,
    type: ExerciseType.roll,
    color: Color(0xFF9B59B6),
    icon: Icons.loop,
  ),
  EyeExercise(
    name: 'DIRECTIONAL',
    subtitle: 'UP · RIGHT · DOWN · LEFT',
    instruction:
        'MOVE ONLY YOUR EYES — NOT YOUR HEAD — TO FOLLOW THE DOT IN EACH DIRECTION.',
    durationSeconds: 16,
    type: ExerciseType.directional,
    color: Color(0xFFE67E22),
    icon: Icons.open_with_outlined,
  ),
  EyeExercise(
    name: 'PALMING',
    subtitle: 'DEEP REST',
    instruction:
        'RUB YOUR PALMS TOGETHER FOR WARMTH, THEN GENTLY CUP THEM OVER YOUR CLOSED EYES.\nBREATHE SLOWLY.',
    durationSeconds: 30,
    type: ExerciseType.countdown,
    color: Color(0xFF95A5A6),
    icon: Icons.back_hand_outlined,
  ),
];

// ── Screen ─────────────────────────────────────────────────────────────────────

class EyeExerciseScreen extends StatefulWidget {
  const EyeExerciseScreen({super.key});

  @override
  State<EyeExerciseScreen> createState() => _EyeExerciseScreenState();
}

class _EyeExerciseScreenState extends State<EyeExerciseScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _running = false;
  bool _sessionComplete = false;
  int _sessionsToday = 0;
  DateTime _sessionStartTime = DateTime.now();

  late AnimationController _exerciseCtrl;
  late AnimationController _countdownCtrl;

  final Box _box = Hive.box('gymBox');
  static const _kSessionsKey = 'eyeSessions';
  static const _kSessionsDateKey = 'eyeSessionsDate';

  @override
  void initState() {
    super.initState();
    _exerciseCtrl = AnimationController(vsync: this, duration: Duration.zero);
    _countdownCtrl = AnimationController(vsync: this, duration: Duration.zero);
    _loadSessions();
  }

  @override
  void dispose() {
    _exerciseCtrl.dispose();
    _countdownCtrl.dispose();
    super.dispose();
  }

  // ── Persistence ───────────────────────────────────────────────────────────────

  String _todayKey() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  void _loadSessions() {
    final storedDate = _box.get(_kSessionsDateKey, defaultValue: '');
    if (storedDate == _todayKey()) {
      _sessionsToday = _box.get(_kSessionsKey, defaultValue: 0) as int;
    } else {
      _sessionsToday = 0;
    }
  }

  void _saveSession() {
    _box.put(_kSessionsKey, _sessionsToday);
    _box.put(_kSessionsDateKey, _todayKey());
  }

  // ── Exercise control ──────────────────────────────────────────────────────────

  EyeExercise get _current => _exercises[_currentIndex];

  void _start() {
    if (_running) {
      _pause();
      return;
    }
    setState(() => _running = true);

    _exerciseCtrl.dispose();
    _exerciseCtrl = AnimationController(
      vsync: this,
      duration: Duration(seconds: _current.durationSeconds),
    );

    _countdownCtrl.dispose();
    _countdownCtrl = AnimationController(
      vsync: this,
      duration: Duration(seconds: _current.durationSeconds),
    );

    _exerciseCtrl.forward();
    _countdownCtrl.forward();

    _exerciseCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onExerciseDone();
      }
    });
  }

  void _pause() {
    setState(() => _running = false);
    _exerciseCtrl.stop();
    _countdownCtrl.stop();
  }

  void _reset() {
    _pause();
    _exerciseCtrl.reset();
    _countdownCtrl.reset();
  }

  void _onExerciseDone() {
    setState(() => _running = false);

    final isLast = _currentIndex == _exercises.length - 1;
    if (isLast) {
      setState(() {
        _sessionComplete = true;
        _sessionsToday++;
      });
      _saveSession();
      _sessionStartTime = DateTime.now(); // record when session finished
    } else {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          setState(() => _currentIndex++);
          _reset();
        }
      });
    }
  }

  void _skip() {
    _reset();
    if (_currentIndex < _exercises.length - 1) {
      setState(() => _currentIndex++);
    }
  }

  void _restartSession() {
    _reset();
    setState(() {
      _currentIndex = 0;
      _sessionComplete = false;
      _sessionStartTime = DateTime.now();
    });
  }

  // ── PDF Export ────────────────────────────────────────────────────────────────

  Future<void> _downloadPdf() async {
    final doc = pw.Document();

    final now = _sessionStartTime;
    final dateStr =
        '${now.day.toString().padLeft(2, '0')} / ${now.month.toString().padLeft(2, '0')} / ${now.year}';
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final totalTime =
        _exercises.fold<int>(0, (sum, e) => sum + e.durationSeconds);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => [
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              color: const PdfColor.fromInt(0xFF111111),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'EYE WELLNESS REPORT',
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                    color: const PdfColor.fromInt(0xFFFF5F5F),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'PRECISION DAILY TRACKER',
                  style: pw.TextStyle(
                    fontSize: 10,
                    color: const PdfColor.fromInt(0xFF666666),
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // Session Summary
          pw.Text(
            'SESSION SUMMARY',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 2,
              color: const PdfColor.fromInt(0xFF666666),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: const PdfColor.fromInt(0xFF242424)),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _pdfStat('DATE', dateStr),
                _pdfStat('TIME', timeStr),
                _pdfStat('EXERCISES', '${_exercises.length}'),
                _pdfStat('TOTAL TIME', '${totalTime}s'),
                _pdfStat('SESSION #', '$_sessionsToday'),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // Exercise Breakdown
          pw.Text(
            'EXERCISE BREAKDOWN',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 2,
              color: const PdfColor.fromInt(0xFF666666),
            ),
          ),
          pw.SizedBox(height: 10),

          ..._exercises.asMap().entries.map((entry) {
            final idx = entry.key;
            final ex = entry.value;
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 10),
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: const PdfColor.fromInt(0xFF242424)),
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(
                    width: 28,
                    height: 28,
                    decoration: pw.BoxDecoration(
                      color: const PdfColor.fromInt(0xFFFF5F5F),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    alignment: pw.Alignment.center,
                    child: pw.Text(
                      '${idx + 1}',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          ex.name,
                          style: pw.TextStyle(
                            fontSize: 13,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          ex.subtitle,
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          ex.instruction.replaceAll('\n', ' '),
                          style: const pw.TextStyle(
                            fontSize: 9,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Text(
                    '${ex.durationSeconds}s',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: const PdfColor.fromInt(0xFFFF5F5F),
                    ),
                  ),
                ],
              ),
            );
          }),

          pw.SizedBox(height: 20),
          // Footer
          pw.Text(
            '✓ ALL EXERCISES COMPLETED — GREAT WORK ON YOUR VISION WELLNESS!',
            style: pw.TextStyle(
              fontSize: 9,
              color: const PdfColor.fromInt(0xFF2ECC71),
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => doc.save(),
      name: 'Eye_Wellness_Report_$dateStr.pdf',
    );
  }

  pw.Widget _pdfStat(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
        ),
      ],
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: const LogoAppBar(title: 'Eye Exercises', showBackButton: true),
      body: _sessionComplete ? _buildComplete() : _buildExercise(),
    );
  }

  // ── Exercise UI ───────────────────────────────────────────────────────────────

  Widget _buildExercise() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      child: Column(
        children: [
          _buildProgressPills(),
          const SizedBox(height: 24),

          _buildStatsRow(),
          const SizedBox(height: 28),

          Text(
            _current.name,
            style: const TextStyle(
                color: textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            _current.subtitle,
            style: TextStyle(color: _current.color, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 28),

          _buildAnimationArea(),
          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              _current.instruction,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: labelColor, fontSize: 13, height: 1.6, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 32),

          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildProgressPills() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_exercises.length, (i) {
        final done = i < _currentIndex;
        final active = i == _currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: done
                ? const Color(0xFF2ECC71)
                : active
                    ? _current.color
                    : surface2Color,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _statCard('SESSIONS', '$_sessionsToday', Icons.today_outlined),
        const SizedBox(width: 10),
        _statCard(
            'STEP',
            '${_currentIndex + 1}/${_exercises.length}',
            Icons.fitness_center_outlined),
        const SizedBox(width: 10),
        _statCard(
            'TIME',
            '${_current.durationSeconds}S',
            Icons.timer_outlined),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: labelColor),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    color: textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: labelColor, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimationArea() {
    final size = MediaQuery.of(context).size.width * 0.7;
    final clampedSize = size.clamp(200.0, 300.0);

    return AnimatedBuilder(
      animation: _exerciseCtrl,
      builder: (_, __) {
        return Container(
          width: clampedSize,
          height: clampedSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: surfaceColor,
            border: Border.all(
                color: _current.color.withOpacity(0.2), width: 1.5),
          ),
          child: _current.type == ExerciseType.countdown
              ? _buildCountdownRing(clampedSize)
              : CustomPaint(
                  painter: _EyeGuidePainter(
                    type: _current.type,
                    progress: _exerciseCtrl.value,
                    color: _current.color,
                  ),
                ),
        );
      },
    );
  }

  Widget _buildCountdownRing(double size) {
    final total = _current.durationSeconds;
    final remaining =
        (total - (_countdownCtrl.value * total)).ceil();

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: size - 20,
          height: size - 20,
          child: CircularProgressIndicator(
            value: 1 - _countdownCtrl.value,
            strokeWidth: 6,
            backgroundColor: surface2Color,
            color: _current.color,
            strokeCap: StrokeCap.round,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _running ? '$remaining' : '${_current.durationSeconds}',
              style: const TextStyle(
                  color: textPrimary,
                  fontSize: 54,
                  fontWeight: FontWeight.w200),
            ),
            const Text('SECONDS',
                style: TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildControls() {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
          child: IconButton(
            onPressed: _reset,
            icon: const Icon(Icons.refresh_rounded),
            color: textSecondary,
            iconSize: 22,
          ),
        ),
        const SizedBox(width: 14),

        Expanded(
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _current.color,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _start,
              child: Text(
                _running ? 'PAUSE' : 'START',
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),

        Container(
          decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
          child: IconButton(
            onPressed: _skip,
            icon: const Icon(Icons.skip_next_rounded),
            color: textSecondary,
            iconSize: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildComplete() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF132A3A),
                border: Border.all(
                    color: const Color(0xFF2ECC71), width: 2),
              ),
              child: const Icon(Icons.check_rounded,
                  color: Color(0xFF2ECC71), size: 44),
            ),
            const SizedBox(height: 32),

            const Text('SESSION COMPLETE',
                style: TextStyle(
                    color: textPrimary,
                    fontSize: 22,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            const Text(
              'ALL GUIDED EXERCISES FINISHED.\nYOUR VISION WELLNESS IS IMPROVED.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: labelColor, fontSize: 13, height: 1.6, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 40),

            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome,
                      color: accentColor, size: 20),
                  const SizedBox(width: 14),
                  Text(
                    'COMPLETED SESSIONS: $_sessionsToday',
                    style: const TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A1A1A),
                  foregroundColor: const Color(0xFF2ECC71),
                  elevation: 0,
                  side: const BorderSide(color: Color(0xFF2ECC71), width: 1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _downloadPdf,
                label: const Text('DOWNLOAD REPORT',
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _restartSession,
                child: const Text('RESTART SESSION',
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EyeGuidePainter extends CustomPainter {
  final ExerciseType type;
  final double progress; 
  final Color color;

  const _EyeGuidePainter({
    required this.type,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.35; 

    final trackPaint = Paint()
      ..color = borderColor.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..isAntiAlias = true;

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    switch (type) {
      case ExerciseType.roll:
        canvas.drawCircle(Offset(cx, cy), r, trackPaint);
        final angle = progress * 2 * pi * 4 - pi / 2; // 4 rotations
        final dx = cx + cos(angle) * r;
        final dy = cy + sin(angle) * r;
        canvas.drawCircle(Offset(dx, dy), 14, dotPaint);
        canvas.drawCircle(Offset(dx, dy), 6, innerPaint);

      case ExerciseType.focusShift:
        canvas.drawCircle(Offset(cx, cy), r * 0.3, trackPaint);
        canvas.drawCircle(Offset(cx, cy), r, trackPaint);

        final cycle = (progress * 5) % 1.0; 
        final isNear = cycle < 0.5;
        final dotRadius = isNear
            ? lerpDouble(16.0, 8.0, cycle * 2)!
            : lerpDouble(8.0, 16.0, (cycle - 0.5) * 2)!;
        final opacity = isNear
            ? lerpDouble(1.0, 0.4, cycle * 2)!
            : lerpDouble(0.4, 1.0, (cycle - 0.5) * 2)!;

        canvas.drawCircle(
          Offset(cx, cy),
          dotRadius,
          Paint()
            ..color = color.withOpacity(opacity)
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          Offset(cx, cy),
          dotRadius * 0.4,
          innerPaint,
        );

      case ExerciseType.directional:
        final directions = [
          Offset(cx, cy - r),       
          Offset(cx + r, cy),       
          Offset(cx, cy + r),       
          Offset(cx - r, cy),       
        ];

        for (final pos in directions) {
          canvas.drawCircle(pos, 8, trackPaint);
        }
        canvas.drawLine(Offset(cx, cy - r + 10), Offset(cx, cy + r - 10), trackPaint);
        canvas.drawLine(Offset(cx - r + 10, cy), Offset(cx + r - 10, cy), trackPaint);

        final segmentIndex = (progress * 4).floor().clamp(0, 3);
        final target = directions[segmentIndex];
        canvas.drawCircle(target, 16, dotPaint);
        canvas.drawCircle(target, 7, innerPaint);

      case ExerciseType.countdown:
        break; 
    }
  }

  @override
  bool shouldRepaint(_EyeGuidePainter old) =>
      old.progress != progress || old.type != type;
}

double? lerpDouble(double a, double b, double t) => a + (b - a) * t;
