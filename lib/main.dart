import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

// İçeriğin okunacağı adresler (sırayla denenir).
const List<String> kFeedUrls = [
  'https://raw.githubusercontent.com/burakkoc600-sketch/erbaa-ram/main/feed.json',
  'https://burakkoc600-sketch.github.io/erbaa-ram/feed.json',
  'https://cdn.jsdelivr.net/gh/burakkoc600-sketch/erbaa-ram@main/feed.json',
];

// Sıcak Kum & Orman Yeşili renk paleti
const Color kForest = Color(0xFF14532D);
const Color kForestDark = Color(0xFF0C351C);
const Color kForestMid = Color(0xFF1E7140);
const Color kSandBg = Color(0xFFF7F6F2);
const Color kSandDeep = Color(0xFFEAE4D5);
const Color kAmber = Color(0xFFD97706);
const Color kAmberDark = Color(0xFF9A4E04);
const Color kInk = Color(0xFF27272A);
const Color kMuted = Color(0xFF64625A);

final _logoBytes = base64Decode(_logoB64);

void main() => runApp(const RamApp());

class RamApp extends StatelessWidget {
  const RamApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Erbaa RAM Mobil',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: kForest)
              .copyWith(primary: kForest, secondary: kAmber),
          scaffoldBackgroundColor: kSandBg,
          useMaterial3: true,
        ),
        home: const SplashPage(),
      );
}

const _sample = {
  'announcements': [
    {
      'title': 'Hoş geldiniz',
      'date': '2026-12-08',
      'summary': 'Erbaa RAM Mobil ile duyuru ve haberlere ulaşın.',
      'content': 'Bu bir örnek haberdir. feed.json dosyanızı hazırlayınca '
          'gerçek haberleriniz burada görünecek.',
    }
  ],
  'faq': [
    {'question': 'Örnek soru?', 'answer': 'Örnek cevap burada görünür.', 'image': ''}
  ],
};

Future> loadFeed() async {
  String lastError = '';
  for (final u in kFeedUrls) {
    try {
      final r =
          await http.get(Uri.parse(u)).timeout(const Duration(seconds: 8));
      if (r.statusCode == 200) {
        return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      }
      lastError = 'Sunucu yanıtı: ${r.statusCode}';
    } catch (e) {
      lastError = e.toString();
    }
  }
  return {..._sample, '_error': lastError};
}

Future<void> openUrl(BuildContext context, String? url) async {
  if (url == null || url.isEmpty) return;
  final ok = await launchUrl(Uri.parse(url),
      mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı')));
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 3, vsync: this)
        ..addListener(() {
          if (!_tabController.indexIsChanging) setState(() {});
        });
  late Future> _feed = loadFeed();

  Future<void> _refresh() async {
    setState(() => _feed = loadFeed());
    await _feed;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Color> get _headerGradient {
    switch (_tabController.index) {
      case 1:
        return const [Color(0xFF0E4025), Color(0xFF217A45)];
      case 2:
        return const [Color(0xFF14532D), Color(0xFF9A5B13)];
      default:
        return const [Color(0xFF0C351C), Color(0xFF1B6439)];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        elevation: 6,
        shadowColor: Colors.black45,
        surfaceTintColor: Colors.transparent,
        backgroundColor: kForest,
        foregroundColor: Colors.white,
        centerTitle: true,
        flexibleSpace: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _headerGradient,
            ),
          ),
        ),
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.white, Color(0xFFF5C26B)],
              ),
              boxShadow: [
                BoxShadow(
                    color: Colors.black38,
                    blurRadius: 10,
                    offset: Offset(0, 3))
              ],
            ),
            child: ClipOval(
                child: Image.memory(_logoBytes, width: 42, height: 42)),
          ),
          const SizedBox(width: 12),
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ERBAA RAM',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.2,
                      height: 1.1)),
              Text('MOBİL REHBERLİK',
                  style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 3.2,
                      color: Color(0xFFF3DEC0))),
            ],
          ),
        ]),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            border: const Border(
              bottom: BorderSide(color: Color(0xFFFBBF24), width: 3.5),
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.0),
                Colors.white.withValues(alpha: 0.14),
              ],
            ),
          ),
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
          unselectedLabelStyle: const TextStyle(fontSize: 12.5),
          tabs: const [
            Tab(icon: Icon(Icons.campaign_rounded, size: 22), text: 'Duyurular'),
            Tab(
                icon: Icon(Icons.accessibility_new_rounded, size: 22),
                text: 'Özel Eğitim'),
            Tab(
                icon: Icon(Icons.psychology_rounded, size: 22),
                text: 'Rehberlik'),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFCFBF7),
            border: Border(
              top: BorderSide(color: kForest.withValues(alpha: 0.12), width: 1),
            ),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x1414532D),
                  blurRadius: 12,
                  offset: Offset(0, -3))
            ],
          ),
          child: Row(children: [
            SizedBox(
              height: 46,
              width: 64,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kForestMid,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => openUrl(context, 'tel:03567156625'),
                child: const Icon(Icons.phone_in_talk_rounded, size: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 46,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: kAmber,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        letterSpacing: 1),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () =>
                      openUrl(context, 'https://ramdevu.meb.gov.tr/'),
                  icon: const Icon(Icons.event_available_rounded),
                  label: const Text('RAMDEVU RANDEVU'),
                ),
              ),
            ),
          ]),
        ),
      ),
      body: _Backdrop(
        tabIndex: _tabController.index,
        child: FutureBuilder>(
          future: _feed,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(
                  child: CircularProgressIndicator(color: kForest));
            }
            final data = snap.data ?? _sample;
            final news = List>.from(
                data['announcements'] ?? data['news'] ?? []);
            final ozel = List>.from(
                data['faq_ozel_egitim'] ?? data['faq'] ?? []);
            final reh =
                List>.from(data['faq_rehberlik'] ?? []);
            final err = data['_error'] as String?;
            return Column(children: [
              if (err != null) _ErrorBanner(err),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    RefreshIndicator(
                      color: kForest,
                      onRefresh: _refresh,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                        itemCount: news.length,
                        itemBuilder: (_, i) => NewsCard(item: news[i]),
                      ),
                    ),
                    _FaqList(
                      items: ozel,
                      onRefresh: _refresh,
                      accent: kForestMid,
                      icon: Icons.accessibility_new_rounded,
                    ),
                    _FaqList(
                      items: reh,
                      onRefresh: _refresh,
                      accent: kAmberDark,
                      icon: Icons.psychology_rounded,
                    ),
                  ],
                ),
              )
            ]);
          },
        ),
      ),
    );
  }
}

class NewsCard extends StatefulWidget {
  final Map<String, dynamic> item;
  const NewsCard({super.key, required this.item});
  @override
  State<NewsCard> createState() => _NewsCardState();
}

class _NewsCardState extends State<NewsCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final img = item['image'] as String?;
    final url = item['url'] as String?;
    final date = item['date'] as String? ?? '';
    final body = (item['content'] ?? item['summary'] ?? '') as String;
    final hasImg = img != null && img.isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kForest.withValues(alpha: 0.12)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1814532D),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _open = !_open),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 205,
            width: double.infinity,
            child: Stack(fit: StackFit.expand, children: [
              if (hasImg)
                Image.network(img,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _PlaceholderBg())
              else
                const _PlaceholderBg(),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x220C351C),
                      Color(0x00000000),
                      Color(0xDD071F10)
                    ],
                    stops: [0.0, 0.35, 1.0],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: kForestDark.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Text(
                    'DUYURU',
                    style: TextStyle(
                      color: Color(0xFFFBBF24),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['title'] ?? '',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              height: 1.25)),
                      if (date.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded,
                                  size: 12, color: Colors.white70),
                              const SizedBox(width: 5),
                              Text(date,
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                    ]),
              ),
              Positioned(
                top: 10,
                right: 12,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.black45,
                  child: Icon(
                      _open
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: Colors.white),
                ),
              ),
            ]),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _open
                ? Container(
                    width: double.infinity,
                    color: kSandBg,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(body,
                              style: const TextStyle(
                                  fontSize: 14.5,
                                  height: 1.55,
                                  color: kInk)),
                          if (url != null && url.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: kForest,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () => openUrl(context, url),
                              icon: const Icon(Icons.open_in_new_rounded,
                                  size: 18),
                              label: const Text('Belgeyi / Bağlantıyı Aç'),
                            ),
                          ],
                        ]),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ]),
      ),
    );
  }
}

class _PlaceholderBg extends StatelessWidget {
  const _PlaceholderBg();
  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E7140), Color(0xFF14532D)],
          ),
        ),
        child: Center(
            child: Icon(Icons.campaign, size: 64, color: Colors.white24)),
      );
}

class FaqTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final Color accent;
  final IconData icon;
  const FaqTile(
      {super.key,
      required this.item,
      this.accent = kForestMid,
      this.icon = Icons.help_outline});

  @override
  Widget build(BuildContext context) {
    final img = item['image'] as String?;
    final answer = item['answer'] as String? ?? '';
    final title = item['question'] as String? ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.25), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: accent, width: 5),
          ),
        ),
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: accent),
          ),
          iconColor: accent,
          collapsedIconColor: kMuted,
          title: Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 15, color: kForest)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (answer.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(answer,
                    style: const TextStyle(
                        fontSize: 14.5, height: 1.5, color: kInk)),
              ),
            if (img != null && img.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: accent.withValues(alpha: 0.2)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                ImageViewer(url: img, title: title))),
                    child: Image.network(
                      img,
                      fit: BoxFit.cover,
                      loadingBuilder: (c, child, p) => p == null
                          ? child
                          : const Padding(
                              padding: EdgeInsets.all(32),
                              child: Center(
                                  child: CircularProgressIndicator(
                                      color: kForest))),
                      errorBuilder: (_, __, ___) => const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Görsel yüklenemedi'),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.zoom_in_rounded, size: 15, color: accent),
                  const SizedBox(width: 4),
                  Text('Tam ekran incelemek için görsele dokunun',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: accent)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ImageViewer extends StatelessWidget {
  final String url;
  final String title;
  const ImageViewer({super.key, required this.url, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: kForestDark,
        foregroundColor: Colors.white,
        title: Text(title, style: const TextStyle(fontSize: 16)),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 5,
          child: Image.network(url),
        ),
      ),
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2500))
    ..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => const HomePage(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      ));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logoFade = CurvedAnimation(
        parent: _c, curve: const Interval(0.0, 0.4, curve: Curves.easeOut));
    final logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(
            parent: _c,
            curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack)));
    final textFade = CurvedAnimation(
        parent: _c, curve: const Interval(0.35, 0.8, curve: Curves.easeOut));
    final textSlide =
        Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
            .animate(textFade);

    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4C7C5E), Color(0xFF235C39), Color(0xFF0E3B20)],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment(0.2, 0.2),
              colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(painter: _HexPainter(_c.value)),
        ),
        const CustomPaint(painter: _WavePainter()),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.1,
              colors: [Color(0x00000000), Color(0x55061F10)],
              stops: [0.55, 1.0],
            ),
          ),
        ),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            FadeTransition(
              opacity: logoFade,
              child: ScaleTransition(
                scale: logoScale,
                child: SizedBox(
                  width: 300,
                  height: 260,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      const Positioned(
                        left: -20,
                        top: -40,
                        width: 340,
                        height: 340,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(colors: [
                                Color(0x66FFFFFF),
                                Color(0x00FFFFFF)
                              ]),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black38,
                                blurRadius: 28,
                                offset: Offset(0, 12))
                          ],
                        ),
                        child: Image.memory(_logoBytes, width: 230, height: 230),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            FadeTransition(
              opacity: textFade,
              child: SlideTransition(
                position: textSlide,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('ERBAA\nRAM',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 60,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                          shadows: [
                            Shadow(
                                color: Colors.black26,
                                blurRadius: 12,
                                offset: Offset(0, 4))
                          ])),
                  const SizedBox(height: 12),
                  Container(width: 56, height: 2, color: const Color(0xFFF3DEC0)),
                  const SizedBox(height: 12),
                  const Text('MOBİL',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 6)),
                ]),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _HexPainter extends CustomPainter {
  final double t;
  _HexPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    const r = 38.0;
    final w = math.sqrt(3) * r;
    final fade = (t * 2.5).clamp(0.0, 1.0);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Color.fromRGBO(255, 255, 255, 0.09 * fade);
    final rows = (size.height / (r * 1.5)).ceil() + 1;
    final cols = (size.width / w).ceil() + 1;
    for (var j = -1; j < rows; j++) {
      for (var i = -1; i < cols; i++) {
        final cx = i * w + (j.isOdd ? w / 2 : 0);
        final cy = j * r * 1.5;
        final path = Path();
        for (var k = 0; k < 6; k++) {
          final a = math.pi / 180 * (60 * k - 30);
          final x = cx + r * math.cos(a);
          final y = cy + r * math.sin(a);
          if (k == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();
        canvas.drawPath(path, line);
        if ((i * 7 + j * 13).abs() % 6 == 0) {
          final tw =
              0.5 + 0.5 * math.sin(2 * math.pi * (t * 1.2 + (i + j) * 0.19));
          final p = Offset(cx + r * math.cos(-math.pi / 6),
              cy + r * math.sin(-math.pi / 6));
          canvas.drawCircle(
              p,
              7,
              Paint()
                ..color = Color.fromRGBO(255, 255, 255, 0.35 * tw * fade)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
          canvas.drawCircle(
              p,
              2.4,
              Paint()
                ..color =
                    Color.fromRGBO(255, 255, 255, (0.45 + 0.5 * tw) * fade));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HexPainter old) => old.t != t;
}

class _WavePainter extends CustomPainter {
  const _WavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    void wave(double base, double amp, Color color, double phase) {
      final path = Path()
        ..moveTo(0, size.height)
        ..lineTo(0, size.height * base);
      for (double x = 0; x <= size.width; x += 4) {
        path.lineTo(
            x,
            size.height * base +
                amp * math.sin(x / size.width * 2 * math.pi + phase));
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    wave(0.86, 14, const Color(0x33FFFFFF), 0.0);
    wave(0.90, 12, const Color(0x400A351C), 2.0);
    wave(0.94, 10, const Color(0x66072413), 4.0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FaqList extends StatelessWidget {
  final List> items;
  final Future<void> Function() onRefresh;
  final Color accent;
  final IconData icon;
  const _FaqList({
    required this.items,
    required this.onRefresh,
    required this.accent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: accent,
      onRefresh: onRefresh,
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Center(
                  child: Text('Bu bölüme yakında sorular eklenecek.',
                      style: TextStyle(color: kMuted)),
                ),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
              itemCount: items.length,
              itemBuilder: (c, i) =>
                  FaqTile(item: items[i], accent: accent, icon: icon),
            ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner(this.message);

  @override
  Widget build(BuildContext context) {
    final m = message.length > 160 ? message.substring(0, 160) : message;
    return Container(
      width: double.infinity,
      color: const Color(0xFFFEF3C7),
      padding: const EdgeInsets.all(10),
      child: Text(
        'İçerik yüklenemedi, örnek içerik gösteriliyor. '
        'İnternet bağlantınızı kontrol edin.\n($m)',
        style: const TextStyle(fontSize: 12, color: kAmberDark),
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  final Widget child;
  final int tabIndex;
  const _Backdrop({required this.child, this.tabIndex = 0});

  static Widget _glow(double size, Color color) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
          ),
        ),
      );

  List<Color> get _bgGradient {
    switch (tabIndex) {
      case 1:
        return const [Color(0xFFE7EFE9), Color(0xFFF7F6F2), Color(0xFFDFEBE2)];
      case 2:
        return const [Color(0xFFF5ECDA), Color(0xFFFAF8F3), Color(0xFFECE1C8)];
      default:
        return const [Color(0xFFF2EDE2), Color(0xFFF7F6F2), Color(0xFFE6DFCE)];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _bgGradient,
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
      ),
      Positioned(
          top: -90,
          right: -70,
          child: _glow(300, const Color(0xCCFCFBF7))),
      Positioned(
          bottom: -120,
          left: -90,
          child: _glow(
              340,
              tabIndex == 2
                  ? const Color(0x33D97706)
                  : const Color(0x3314532D))),
      Positioned.fill(child: child),
    ]);
  }
}

// MEVCUT _logoB64 METNİNİZİ BURAYA KOYUN
const String _logoB64 = '...';
