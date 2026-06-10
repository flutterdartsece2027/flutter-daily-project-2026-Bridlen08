import 'package:flutter/material.dart';

void main() => runApp(const LeadSchoolApp());

class LeadSchoolApp extends StatelessWidget {
  const LeadSchoolApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(fontFamily: 'Roboto', scaffoldBackgroundColor: const Color(0xFFF2F2F2)),
    home: const HomeScreen(),
  );
}

const kPurple = Color(0xFF3F1FCB);
const kOrange = Color(0xFFFF9800);
const kGreen  = Color(0xFF4CAF50);
const kRed    = Color(0xFFF44336);
const kBlue   = Color(0xFF3F51B5);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _topBar(),
              const SizedBox(height: 16),
              _welcomeCard(),
              const SizedBox(height: 14),
              _quickActions(),
              const SizedBox(height: 12),
              _alertBanner(),
              const SizedBox(height: 18),
              _sectionTitle('Get Started'),
              const SizedBox(height: 12),
              _attendanceCard(),
              const SizedBox(height: 20),
              _taskHeader(),
              const SizedBox(height: 12),
              _taskCards(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }


  Widget _topBar() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: Colors.brown.shade300,
          child: ClipOval(
            child: Container(
              color: Colors.brown.shade200,
              child: const Icon(Icons.person, color: Colors.white, size: 26),
            ),
          ),
        ),
        const SizedBox(width: 10),
        RichText(
          text: const TextSpan(
            text: 'Hello ',
            style: TextStyle(fontSize: 18, color: Colors.blueAccent),
            children: [
              TextSpan(text: 'Karthik', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            ],
          ),
        ),
      ]),
      // Grid dots button
      Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: GridView.count(
          crossAxisCount: 2,
          padding: const EdgeInsets.all(10),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(4, (_) => Container(
            decoration: const BoxDecoration(color: kOrange, shape: BoxShape.circle),
          )),
        ),
      ),
    ],
  );


  Widget _welcomeCard() => _card(
    child: Row(children: [
      // School building illustration
      Container(
        width: 75, height: 75,
        decoration: BoxDecoration(
          color: const Color(0xFFDDE8FF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: CustomPaint(painter: _SchoolPainter()),
      ),
      const SizedBox(width: 14),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // LEAD badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(4)),
          child: const Row(children: [
            Icon(Icons.directions_run, size: 12, color: kOrange),
            SizedBox(width: 3),
            Text('LEAD', style: TextStyle(color: kOrange, fontWeight: FontWeight.bold, fontSize: 11)),
          ]),
        ),
        const SizedBox(height: 4),
        RichText(
          text: const TextSpan(
            text: 'Welcome\nto ',
            style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.3),
            children: [
              TextSpan(text: 'Lead ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
              TextSpan(text: 'School', style: TextStyle(fontWeight: FontWeight.bold, color: kOrange)),
            ],
          ),
        ),
        const SizedBox(height: 2),
        RichText(
          text: const TextSpan(
            text: 'Operates in ',
            style: TextStyle(fontSize: 11, color: Colors.black54),
            children: [
              TextSpan(text: 'Online', style: TextStyle(color: kGreen, fontWeight: FontWeight.bold)),
              TextSpan(text: ' Mode'),
            ],
          ),
        ),
      ]),
    ]),
  );


  Widget _quickActions() => Row(children: [
    _actionTile(child: Column(children: const [
      Text('Pay', style: TextStyle(color: kGreen, fontSize: 18, fontWeight: FontWeight.bold)),
      SizedBox(height: 4),
      Text('Fees Status', style: TextStyle(fontSize: 11, color: Colors.black54)),
    ])),
    const SizedBox(width: 10),
    _actionTile(child: Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
        Text('72%', style: TextStyle(color: kRed, fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(width: 2),
        Icon(Icons.arrow_downward, size: 14, color: kRed),
      ]),
      const SizedBox(height: 4),
      const Text('Attendance', style: TextStyle(fontSize: 11, color: Colors.black54)),
    ])),
    const SizedBox(width: 10),
    _actionTile(child: Column(children: [
      Stack(clipBehavior: Clip.none, children: [
        const Icon(Icons.notifications, size: 26, color: Color(0xFFFFB300)),
        Positioned(
          top: -2, right: -4,
          child: Container(
            width: 10, height: 10,
            decoration: const BoxDecoration(color: kRed, shape: BoxShape.circle),
          ),
        ),
      ]),
      const SizedBox(height: 4),
      const Text('Notification', style: TextStyle(fontSize: 11, color: Colors.black54)),
    ])),
  ]);

  Widget _alertBanner() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(color: kPurple, borderRadius: BorderRadius.circular(12)),
    child: const Text(
      'Attendance below 75% reduces your chances of IIT-JEE by 30% ↓',
      style: TextStyle(color: Colors.white, fontSize: 12.5, height: 1.4),
    ),
  );

  Widget _attendanceCard() => _card(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Attendance Report', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFFF2F2F2), borderRadius: BorderRadius.circular(6)),
          child: const Text('Nov', style: TextStyle(fontSize: 12, color: Colors.black54)),
        ),
      ]),
      const SizedBox(height: 16),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        // Person + chart illustration
        SizedBox(
          width: 60, height: 90,
          child: CustomPaint(painter: _ReportIllustrationPainter()),
        ),
        const SizedBox(width: 8),
        // Bars
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              _Bar(percent: 78, isRed: false, subject: 'Maths'),
              _Bar(percent: 74, isRed: true,  subject: 'Physics'),
              _Bar(percent: 76, isRed: false, subject: 'Chem'),
              _Bar(percent: 65, isRed: true,  subject: 'Bio'),
              _Bar(percent: 75, isRed: false, subject: 'Zoo'),
            ],
          ),
        ),
      ]),
    ]),
  );

  Widget _taskHeader() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      _sectionTitle('Upcoming Task'),
      const Text('See More >', style: TextStyle(fontSize: 12, color: Colors.black54)),
    ],
  );

  Widget _taskCards() => SizedBox(
    height: 150,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: const [
        _TaskCard(bgColor: Color(0xFF5C3D8F), tag: 'TEST', title: 'PHASE TEST 1', date: 'DATE : 4/25/2020',  buttonText: 'Register'),
        SizedBox(width: 12),
        _TaskCard(bgColor: Color(0xFF00ACC1), tag: 'QUIZ FOR THE DAY', title: 'Bio Quiz 1',   date: 'DATE : 11/5/2020', buttonText: 'Take Quiz'),
        SizedBox(width: 12),
        _TaskCard(bgColor: Color(0xFF26A69A), tag: 'QUIZ FOR THE DAY', title: 'Bio Quiz 2',  date: 'DATE : 12/5/2020', buttonText: 'Take Quiz'),
      ],
    ),
  );

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: child,
  );

  Widget _actionTile({required Widget child}) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: child,
    ),
  );

  Widget _sectionTitle(String text) => Text(
    text,
    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPurple),
  );
}

class _SchoolPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;

    // Sky background
    p.color = const Color(0xFFDDE8FF);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(14)), p);

    // Main building body
    p.color = const Color(0xFF5B8CDA);
    canvas.drawRect(Rect.fromLTWH(w * 0.15, h * 0.42, w * 0.70, h * 0.50), p);

    // Building top center tower
    p.color = const Color(0xFF3F6FBB);
    canvas.drawRect(Rect.fromLTWH(w * 0.35, h * 0.28, w * 0.30, h * 0.16), p);

    // Roof triangle (center)
    final roofPath = Path()
      ..moveTo(w * 0.28, h * 0.28)
      ..lineTo(w * 0.50, h * 0.10)
      ..lineTo(w * 0.72, h * 0.28)
      ..close();
    p.color = const Color(0xFFE57373);
    canvas.drawPath(roofPath, p);

    // Left wing
    p.color = const Color(0xFF7BAEE0);
    canvas.drawRect(Rect.fromLTWH(w * 0.05, h * 0.52, w * 0.20, h * 0.40), p);

    // Right wing
    canvas.drawRect(Rect.fromLTWH(w * 0.75, h * 0.52, w * 0.20, h * 0.40), p);

    // Door
    p.color = const Color(0xFF2E5299);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.40, h * 0.62, w * 0.20, h * 0.30),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      ),
      p,
    );

    // Windows - main building
    p.color = const Color(0xFFBBD7F7);
    canvas.drawRect(Rect.fromLTWH(w * 0.20, h * 0.48, w * 0.12, h * 0.10), p);
    canvas.drawRect(Rect.fromLTWH(w * 0.68, h * 0.48, w * 0.12, h * 0.10), p);

    // Flag pole
    p.color = const Color(0xFF888888);
    p.strokeWidth = 1.5;
    p.style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.50, h * 0.04), Offset(w * 0.50, h * 0.12), p);
    p.style = PaintingStyle.fill;
    p.color = const Color(0xFFFF9800);
    canvas.drawRect(Rect.fromLTWH(w * 0.50, h * 0.04, w * 0.10, h * 0.05), p);

    // Ground line
    p.color = const Color(0xFF88B04B);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.92, w, h * 0.08), p);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _ReportIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;

    // Background chart lines (light)
    p.color = const Color(0xFFE8EAF6);
    p.style = PaintingStyle.stroke;
    p.strokeWidth = 1;
    for (int i = 1; i <= 4; i++) {
      canvas.drawLine(Offset(0, h * i / 5), Offset(w * 0.55, h * i / 5), p);
    }
    p.style = PaintingStyle.fill;

    // Small bar chart behind person
    final barW = w * 0.10;
    final bars = [
      [0.05, 0.55, const Color(0xFFE8EAF6)],
      [0.18, 0.70, const Color(0xFFE8EAF6)],
      [0.31, 0.40, const Color(0xFFE8EAF6)],
    ];
    for (final b in bars) {
      p.color = b[2] as Color;
      final bh = h * (b[1] as double);
      canvas.drawRect(Rect.fromLTWH(w * (b[0] as double), h - bh, barW, bh), p);
    }

    // Person - legs
    p.color = const Color(0xFF3F51B5);
    canvas.drawRect(Rect.fromLTWH(w * 0.52, h * 0.72, w * 0.07, h * 0.22), p);
    canvas.drawRect(Rect.fromLTWH(w * 0.62, h * 0.72, w * 0.07, h * 0.22), p);

    // Person - body
    p.color = const Color(0xFF3F51B5);
    canvas.drawRect(Rect.fromLTWH(w * 0.48, h * 0.45, w * 0.25, h * 0.30), p);

    // Person - arm pointing up
    p.color = const Color(0xFFFFCC99);
    canvas.drawRect(Rect.fromLTWH(w * 0.70, h * 0.30, w * 0.07, h * 0.20), p);

    // Person - head
    p.color = const Color(0xFFFFCC99);
    canvas.drawCircle(Offset(w * 0.60, h * 0.36), w * 0.13, p);

    // Pointer dot at top of arm
    p.color = const Color(0xFF4CAF50);
    canvas.drawCircle(Offset(w * 0.735, h * 0.28), w * 0.05, p);

    // Yellow square (legend)
    p.color = const Color(0xFFFFEB3B);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.02, w * 0.12, h * 0.08), p);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _Bar extends StatelessWidget {
  final int percent;
  final bool isRed;
  final String subject;
  const _Bar({required this.percent, required this.isRed, required this.subject});

  @override
  Widget build(BuildContext context) {
    final color = isRed ? kRed : kBlue;
    final barH = (percent / 100) * 80.0;
    return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      Text('$percent%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
      const SizedBox(height: 3),
      Container(
        width: 22, height: barH,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      ),
      const SizedBox(height: 4),
      Text(subject, style: const TextStyle(fontSize: 9, color: Colors.black54)),
    ]);
  }
}

class _TaskCard extends StatelessWidget {
  final Color bgColor;
  final String tag, title, date, buttonText;
  const _TaskCard({required this.bgColor, required this.tag, required this.title, required this.date, required this.buttonText});

  @override
  Widget build(BuildContext context) => Container(
    width: 150,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tag, style: const TextStyle(color: Colors.white70, fontSize: 10, height: 1.3)),
      const SizedBox(height: 6),
      Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(date, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      const Spacer(),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF6B00),
            padding: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 0,
          ),
          child: Text(buttonText, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ),
    ]),
  );
}
