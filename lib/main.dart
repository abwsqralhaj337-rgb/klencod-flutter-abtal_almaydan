
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const AbtalGame());
}

class AbtalGame extends StatelessWidget {
  const AbtalGame({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'أبطال الميدان',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF101C29),
        colorScheme: const ColorScheme.dark(
          primary: Colors.lightBlue,
        ),
      ),
      home: const MainMenu(),
    );
  }
}

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF101C29),
              Color(0xFF263D4C),
              Color(0xFF111A24),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.military_tech,
                size: 100,
                color: Colors.amber,
              ),
              const SizedBox(height: 20),
              const Text(
                'أبطال الميدان',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                'ABTAL ALMAYDAN',
                style: TextStyle(
                  fontSize: 17,
                  color: Colors.lightBlueAccent,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 55),
              GameButton(
                title: 'ابدأ التدريب',
                icon: Icons.play_arrow,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TrainingGame(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 15),
              GameButton(
                title: 'قريباً: اللعب الجماعي',
                icon: Icons.people,
                onPressed: () {
                  showMessage(context, 'اللعب الجماعي سيضاف لاحقاً');
                },
              ),
              const SizedBox(height: 15),
              GameButton(
                title: 'حول اللعبة',
                icon: Icons.info_outline,
                onPressed: () {
                  showMessage(
                    context,
                    'أبطال الميدان - النسخة التجريبية',
                  );
                },
              ),
              const SizedBox(height: 50),
              const Text(
                'إصدار تجريبي 1.0',
                style: TextStyle(color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GameButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onPressed;

  const GameButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF167A9B),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

class TrainingGame extends StatefulWidget {
  const TrainingGame({super.key});

  @override
  State<TrainingGame> createState() => _TrainingGameState();
}

class _TrainingGameState extends State<TrainingGame>
    with SingleTickerProviderStateMixin {
  final Random random = Random();

  int score = 0;
  int level = 1;
  int collected = 0;

  late AnimationController animationController;

  final List<Offset> targets = [
    const Offset(0.20, 0.30),
    const Offset(0.50, 0.23),
    const Offset(0.78, 0.34),
    const Offset(0.35, 0.60),
    const Offset(0.70, 0.68),
  ];

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  void hitTarget(Offset position, Size size) {
    final tap = Offset(
      position.dx / size.width,
      position.dy / size.height,
    );

    for (int i = 0; i < targets.length; i++) {
      final target = targets[i];

      final distance = (tap - target).distance;

      if (distance < 0.09) {
        setState(() {
          score += 10;
          collected++;

          targets[i] = Offset(
            0.10 + random.nextDouble() * 0.80,
            0.20 + random.nextDouble() * 0.60,
          );

          if (collected % 10 == 0) {
            level++;
          }
        });
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ساحة التدريب'),
        backgroundColor: const Color(0xFF172A3A),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF1B3040),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                scoreBox('النقاط', '$score'),
                scoreBox('المستوى', '$level'),
                scoreBox('الأهداف', '$collected'),
              ],
            ),
          ),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    hitTarget(details.localPosition, size);
                  },
                  child: AnimatedBuilder(
                    animation: animationController,
                    builder: (context, child) {
                      return CustomPaint(
                        size: size,
                        painter: ArenaPainter(
                          targets: targets,
                          pulse: animationController.value,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF172A3A),
            child: const Text(
              'المس الأهداف المضيئة لجمع النقاط',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget scoreBox(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.lightBlueAccent,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class ArenaPainter extends CustomPainter {
  final List<Offset> targets;
  final double pulse;

  ArenaPainter({
    required this.targets,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF637B69),
          Color(0xFF344D43),
          Color(0xFF192C2A),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      background,
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    for (int i = 1; i < 10; i++) {
      double y = size.height * i / 10;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    for (final position in targets) {
      final center = Offset(
        position.dx * size.width,
        position.dy * size.height,
      );

      final radius = 24.0 + pulse * 7;

      final glow = Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          12,
        );

      canvas.drawCircle(center, radius + 12, glow);

      final outer = Paint()
        ..color = Colors.lightBlueAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;

      canvas.drawCircle(center, radius, outer);

      final inner = Paint()
        ..color = const Color(0xFF21D6F3);

      canvas.drawCircle(center, 10, inner);

      final centerPaint = Paint()
        ..color = Colors.white;

      canvas.drawCircle(center, 3, centerPaint);
    }

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'ساحة التدريب',
        style: TextStyle(
          color: Colors.white70,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.rtl,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        20,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant ArenaPainter oldDelegate) {
    return oldDelegate.pulse != pulse ||
        oldDelegate.targets != targets;
  }
}
