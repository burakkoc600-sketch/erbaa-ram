import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// İçeriğin okunacağı adresler (sırayla denenir).
const List<String> kFeedUrls = [
  'https://raw.githubusercontent.com/erbaaram-cloud/erbaa-ram-icerik/main/feed.json',
  'https://erbaaram-cloud.github.io/erbaa-ram-icerik/feed.json',
  'https://cdn.jsdelivr.net/gh/erbaaram-cloud/erbaa-ram-icerik@main/feed.json',
];

// RAM logosundan alınan renkler
const Color kNavy = Color(0xFF103F63); // logo laciverdi
const Color kSteel = Color(0xFF526E82); // logo çelik mavisi
const Color kOlive = Color(0xFF777264); // logo zeytin-gri
const Color kBg = Color(0xFFF2F5F7); // sayfa zemini
const Color kTeal = Color(0xFF1E88A8); // aksan (Özel Eğitim)
const Color kGold = Color(0xFFE2B04A); // aksan (Rehberlik, vurgu)
const Color kSand = Color(0xFFD8D2B8); // logo bej tonu
const Color kCard = Color(0xFFFCFDFE); // kart rengi

final _logoBytes = base64Decode(_logoB64);

void main() => runApp(const RamApp());

class RamApp extends StatelessWidget {
  const RamApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Erbaa RAM Mobil',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: kNavy)
              .copyWith(primary: kNavy, secondary: kTeal),
          scaffoldBackgroundColor: kBg,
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

Future<Map<String, dynamic>> loadFeed() async {
  String lastError = '';
  for (final u in kFeedUrls) {
    try {
      final r =
          await http
          .get(Uri.parse(u).replace(queryParameters: {
            't': (DateTime.now().millisecondsSinceEpoch ~/ 60000).toString()
          }))
          .timeout(const Duration(seconds: 8));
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

// Bir içeriğin tüm görsel adresleri (eski tek 'image' alanı da desteklenir)
// Depo taşınsa bile eski görsel adresleri çalışsın diye, bu depoya ait
// raw.githubusercontent.com adreslerini güncel sahip/depo adına çevirir.
String _fixUrl(String u) => u.replaceFirstMapped(
    RegExp(r'^https://raw\.githubusercontent\.com/[^/]+/[^/]+/'),
    (m) => 'https://raw.githubusercontent.com/$kGhOwner/$kGhRepo/');

List<String> imagesOf(Map<String, dynamic> item) {
  final out = <String>[];
  final l = item['images'];
  if (l is List) {
    for (final e in l) {
      if (e is String && e.isNotEmpty) out.add(_fixUrl(e));
    }
  }
  final one = item['image'];
  if (out.isEmpty && one is String && one.isNotEmpty) out.add(_fixUrl(one));
  return out;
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

class _HomePageState extends State<HomePage> {
  late Future<Map<String, dynamic>> _feed = loadFeed();

  Future<void> _refresh() async {
    setState(() => _feed = loadFeed());
    await _feed;
  }

  Future<void> _openMod() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(kTokenKey);
    if (!mounted) return;
    void onPub(Map<String, dynamic> f) =>
        setState(() => _feed = Future.value(f));
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => token == null
            ? ModLogin(onPublished: onPub)
            : ModPanel(api: GhApi(token), onPublished: onPub)));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 68,
          elevation: 6,
          shadowColor: Colors.black54,
          surfaceTintColor: Colors.transparent,
          backgroundColor: kNavy,
          foregroundColor: Colors.white,
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'Moderatör girişi',
              icon: const Icon(Icons.admin_panel_settings_outlined),
              onPressed: _openMod,
            ),
          ],
          flexibleSpace: const Stack(fit: StackFit.expand, children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0B2F4E), Color(0xFF1F6A94)],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment(0, 0.3),
                  colors: [Color(0x2EFFFFFF), Color(0x00FFFFFF)],
                ),
              ),
            ),
          ]),
          title: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black38,
                      blurRadius: 8,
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
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.5,
                        height: 1.1)),
                Text('MOBİL',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 5,
                        color: kSand)),
              ],
            ),
          ]),
          bottom: const TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: kGold,
              indicatorWeight: 3.5,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              unselectedLabelStyle: TextStyle(fontSize: 13),
              tabs: [
            Tab(icon: Icon(Icons.campaign), text: 'Duyurular'),
            Tab(icon: Icon(Icons.accessibility_new), text: 'Özel Eğitim'),
            Tab(icon: Icon(Icons.psychology), text: 'Rehberlik'),
          ]),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0x1A103F63))),
              boxShadow: [
                BoxShadow(
                    color: Color(0x26103F63),
                    blurRadius: 16,
                    offset: Offset(0, -4))
              ],
            ),
            child: Row(children: [
              SizedBox(
                width: 72,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: kTeal,
                      elevation: 3,
                      shadowColor: kNavy),
                  onPressed: () => openUrl(context, 'tel:03567156625'),
                  child: const Icon(Icons.phone),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: kGold,
                      foregroundColor: kNavy,
                      elevation: 3,
                      shadowColor: kNavy),
                  onPressed: () =>
                      openUrl(context, 'https://ramdevu.meb.gov.tr/'),
                  icon: const Icon(Icons.event_available),
                  label: const Text('RAMDEVU'),
                ),
              ),
            ]),
          ),
        ),
        body: _Backdrop(
            child: FutureBuilder<Map<String, dynamic>>(
          future: _feed,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snap.data ?? _sample;
            final news = List<Map<String, dynamic>>.from(
                data['announcements'] ?? data['news'] ?? []);
            final ozel = List<Map<String, dynamic>>.from(
                data['faq_ozel_egitim'] ?? data['faq'] ?? []);
            final reh =
                List<Map<String, dynamic>>.from(data['faq_rehberlik'] ?? []);
            final err = data['_error'] as String?;
            return Column(children: [
              if (err != null) _ErrorBanner(err),
              Expanded(
                  child: TabBarView(children: [
              RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  itemCount: news.length,
                  itemBuilder: (_, i) => NewsCard(item: news[i]),
                ),
              ),
              _FaqList(
                  items: ozel,
                  onRefresh: _refresh,
                  accent: kTeal,
                  icon: Icons.accessibility_new),
              _FaqList(
                  items: reh,
                  onRefresh: _refresh,
                  accent: kGold,
                  icon: Icons.psychology),
            ]))
            ]);
          },
        )),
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
    final urls = imagesOf(item);
    final url = item['url'] as String?;
    final date = item['date'] as String? ?? '';
    final body = (item['content'] ?? item['summary'] ?? '') as String;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
              color: Color(0x2E103F63), blurRadius: 26, offset: Offset(0, 12)),
          BoxShadow(
              color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Card(
      color: kCard,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => setState(() => _open = !_open),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 200,
            width: double.infinity,
            child: Stack(fit: StackFit.expand, children: [
              _HeaderImages(urls: urls),
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xCC000000)],
                      stops: [0.35, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: IgnorePointer(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['title'] ?? '',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                height: 1.2)),
                        if (date.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(date,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                          ),
                      ]),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.black38,
                  child: Icon(
                      _open
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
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
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(body,
                              style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.5,
                                  color: Colors.black87)),
                          if (urls.length > 1) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 72,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: urls.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (c, k) => GestureDetector(
                                  onTap: () => Navigator.push(
                                      c,
                                      MaterialPageRoute(
                                          builder: (_) => ImageViewer(
                                              urls: urls,
                                              initial: k,
                                              title: item['title'] ?? ''))),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(urls[k],
                                        width: 72,
                                        height: 72,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const SizedBox(
                                                width: 72, height: 72)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (url != null && url.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            FilledButton(
                                style: FilledButton.styleFrom(
                                    backgroundColor: kTeal),
                                onPressed: () => openUrl(context, url),
                                child: const Text('Devamı')),
                          ],
                        ]),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ]),
      ),
    ));
  }
}

class _HeaderImages extends StatefulWidget {
  final List<String> urls;
  const _HeaderImages({required this.urls});
  @override
  State<_HeaderImages> createState() => _HeaderImagesState();
}

class _HeaderImagesState extends State<_HeaderImages> {
  int _i = 0;

  Widget _img(String u) => Image.network(u,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => const _PlaceholderBg());

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    if (urls.isEmpty) return const _PlaceholderBg();
    if (urls.length == 1) return _img(urls.first);
    return Stack(fit: StackFit.expand, children: [
      PageView.builder(
        itemCount: urls.length,
        onPageChanged: (v) => setState(() => _i = v),
        itemBuilder: (_, k) => _img(urls[k]),
      ),
      Positioned(
        top: 12,
        left: 12,
        child: IgnorePointer(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(12)),
            child: Text('${_i + 1}/${urls.length}',
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ),
      ),
    ]);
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
            colors: [Color(0xFF1E88A8), Color(0xFF103F63)],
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
      this.accent = kTeal,
      this.icon = Icons.help_outline});

  @override
  Widget build(BuildContext context) {
    final urls = imagesOf(item);
    final answer = item['answer'] as String? ?? '';
    final title = item['question'] as String? ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x24103F63), blurRadius: 18, offset: Offset(0, 8)),
          BoxShadow(
              color: Color(0x12000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Card(
        color: kCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: accent.withAlpha(90)),
        ),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          leading: CircleAvatar(
            radius: 17,
            backgroundColor: accent.withAlpha(40),
            child: Icon(icon, size: 19, color: accent),
          ),
          iconColor: accent,
          collapsedIconColor: kOlive,
          title: Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, color: kNavy)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (answer.isNotEmpty)
              Text(answer, style: const TextStyle(height: 1.5)),
            for (var k = 0; k < urls.length; k++) ...[
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ImageViewer(
                            urls: urls, initial: k, title: title))),
                child: Image.network(
                  urls[k],
                  loadingBuilder: (c, child, p) => p == null
                      ? child
                      : const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator())),
                  errorBuilder: (_, __, ___) =>
                      const Text('Görsel yüklenemedi'),
                ),
              ),
            ],
            if (urls.isNotEmpty) ...[
              const SizedBox(height: 6),
              const Text('Büyütmek için görsele dokunun',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ],
        ),
      ),
    );
  }
}

class ImageViewer extends StatefulWidget {
  final List<String> urls;
  final int initial;
  final String title;
  const ImageViewer(
      {super.key,
      required this.urls,
      required this.initial,
      required this.title});

  @override
  State<ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<ImageViewer> {
  late final PageController _pc = PageController(initialPage: widget.initial);
  late int _i = widget.initial;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.urls.length;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(n > 1 ? '${widget.title}  (${_i + 1}/$n)' : widget.title,
            style: const TextStyle(fontSize: 16)),
      ),
      body: PageView.builder(
        controller: _pc,
        itemCount: n,
        onPageChanged: (v) => setState(() => _i = v),
        itemBuilder: (_, k) => Center(
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 5,
            child: Image.network(widget.urls[k]),
          ),
        ),
      ),
    );
  }
}

double _c01(double v) => v < 0 ? 0.0 : (v > 1 ? 1.0 : v);

class _P {
  final double tx, ty, sx, sy, delay;
  final int r, g, b;
  const _P(this.tx, this.ty, this.sx, this.sy, this.delay, this.r, this.g,
      this.b);
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 4000));
  List<_P> _ps = const [];
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 4500), _go);
    _prepare();
  }

  // Logonun piksellerinden parçacıklar üretir
  Future<void> _prepare() async {
    try {
      final codec = await ui.instantiateImageCodec(_logoBytes);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data != null) {
        final w = img.width, h = img.height;
        const step = 8;
        final rnd = math.Random(7);
        final list = <_P>[];
        for (var y = step ~/ 2; y < h; y += step) {
          for (var x = step ~/ 2; x < w; x += step) {
            final o = (y * w + x) * 4;
            if (data.getUint8(o + 3) < 128) continue;
            final ang = rnd.nextDouble() * 2 * math.pi;
            final r0 = 0.62 + rnd.nextDouble() * 0.65;
            list.add(_P(
                x / w - 0.5,
                y / h - 0.5,
                math.cos(ang) * r0,
                math.sin(ang) * r0,
                rnd.nextDouble() * 0.5,
                data.getUint8(o),
                data.getUint8(o + 1),
                data.getUint8(o + 2)));
          }
        }
        if (mounted) _ps = list;
      }
    } catch (_) {}
    if (mounted) _c.forward();
  }

  void _go() {
    if (_gone || !mounted) return;
    _gone = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => const HomePage(),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _go,
        child: Stack(fit: StackFit.expand, children: [
          // Ana renk geçişi (logo renklerinden)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF6C93B3),
                  Color(0xFF3A6285),
                  Color(0xFF103F63)
                ],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
          ),
          // Sol üstten gelen ışık huzmesi
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment(0.2, 0.2),
                colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
              ),
            ),
          ),
          // Altıgen ağ deseni ve yanıp sönen düğümler
          AnimatedBuilder(
            animation: _c,
            builder: (_, __) => CustomPaint(painter: _HexPainter(_c.value)),
          ),
          // Alt dalgalar
          const CustomPaint(painter: _WavePainter()),
          // Kenarlarda hafif gölge (derinlik)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [Color(0x00000000), Color(0x55041A2E)],
                stops: [0.55, 1.0],
              ),
            ),
          ),
          LayoutBuilder(builder: (context, bc) {
            final w = bc.maxWidth, h = bc.maxHeight;
            final ls = math.min(230.0, w * 0.62);
            final c = Offset(w / 2, h * 0.37);
            return AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final t = _c.value;
                final logoOp = _c01((t - 0.72) / 0.14);
                final textOp = _c01((t - 0.80) / 0.17);
                return Stack(children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _IntroPainter(t, _ps, c, ls)),
                  ),
                  Positioned(
                    left: c.dx - ls * 0.6,
                    top: c.dy - ls * 0.6,
                    width: ls * 1.2,
                    height: ls * 1.2,
                    child: CustomPaint(painter: _RingPainter(t)),
                  ),
                  Positioned(
                    left: c.dx - ls / 2,
                    top: c.dy - ls / 2,
                    width: ls,
                    height: ls,
                    child: Opacity(
                      opacity: logoOp,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black38,
                                blurRadius: 28,
                                offset: Offset(0, 12))
                          ],
                        ),
                        child: Image.memory(_logoBytes, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: c.dy + ls / 2 + 26,
                    child: Opacity(
                      opacity: textOp,
                      child: Transform.translate(
                        offset: Offset(0, (1 - textOp) * 16),
                        child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('ERBAA\nRAM',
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
                              SizedBox(height: 12),
                              SizedBox(
                                  width: 56,
                                  height: 2,
                                  child: ColoredBox(color: kSand)),
                              SizedBox(height: 12),
                              Text('MOBİL',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 6)),
                            ]),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 28,
                    child: Opacity(
                      opacity: textOp,
                      child: const Text('Erbaa Rehberlik ve Araştırma Merkezi',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              letterSpacing: 1.2)),
                    ),
                  ),
                ]);
              },
            );
          }),
        ]),
      ),
    );
  }
}

// Damla düşer, dalgalar yayılır, parçacıklar logoyu oluşturur
class _IntroPainter extends CustomPainter {
  final double t;
  final List<_P> ps;
  final Offset c;
  final double ls;
  _IntroPainter(this.t, this.ps, this.c, this.ls);

  @override
  void paint(Canvas canvas, Size size) {
    // 1) Damla
    if (t < 0.25) {
      final td = _c01(t / 0.22);
      final y = -40 + (c.dy + 40) * td * td;
      final h = 22 + 26 * td;
      final a = t < 0.22 ? 1.0 : _c01(1 - (t - 0.22) / 0.03);
      const r = 7.0;
      canvas.drawCircle(
          Offset(c.dx, y),
          16,
          Paint()
            ..color = Color.fromRGBO(220, 235, 255, 0.35 * a)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
      final path = Path()
        ..moveTo(c.dx, y - h)
        ..cubicTo(
            c.dx + r * 0.2, y - h * 0.55, c.dx + r, y - r * 0.9, c.dx + r, y)
        ..arcToPoint(Offset(c.dx - r, y), radius: const Radius.circular(r))
        ..cubicTo(c.dx - r, y - r * 0.9, c.dx - r * 0.2, y - h * 0.55, c.dx,
            y - h)
        ..close();
      canvas.drawPath(path, Paint()..color = Color.fromRGBO(238, 247, 255, a));
    }

    // 2) Çarpma parlaması ve halkalar
    final fu = _c01((t - 0.22) / 0.14);
    if (t >= 0.22 && fu < 1) {
      canvas.drawCircle(
          c,
          10 + ls * 0.6 * fu,
          Paint()
            ..color = Color.fromRGBO(235, 245, 255, 0.35 * (1 - fu))
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    }
    for (var k = 0; k < 3; k++) {
      final u = (t - (0.22 + k * 0.06)) / 0.32;
      if (u <= 0 || u >= 1) continue;
      final e = 1 - math.pow(1 - u, 3).toDouble();
      final rad = 18 + (ls * 0.95 + k * 26 - 18) * e;
      canvas.drawCircle(
          c,
          rad,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5 - 2.3 * u
            ..color = Color.fromRGBO(235, 245, 255, 0.55 * (1 - u)));
    }

    // 3) Parçacıklar logoya doğru akar
    final lt = _c01((t - 0.26) / 0.54);
    final fade = 1 - _c01((t - 0.78) / 0.10);
    if (lt > 0 && fade > 0 && ps.isNotEmpty) {
      final sz = ls * 0.017;
      final paint = Paint();
      for (final p in ps) {
        final pt = _c01((lt - p.delay) / (1 - p.delay));
        final a = _c01(pt * 5) * fade;
        if (a <= 0.01) continue;
        final e = pt < 0.5
            ? 4 * pt * pt * pt
            : 1 - math.pow(-2 * pt + 2, 3).toDouble() / 2;
        final vx = p.sx + (p.tx - p.sx) * e;
        final vy = p.sy + (p.ty - p.sy) * e;
        final ang = (1 - e) * 1.6;
        final ca = math.cos(ang), sa = math.sin(ang);
        paint.color = Color.fromRGBO(p.r, p.g, p.b, a);
        canvas.drawCircle(
            Offset(c.dx + (vx * ca - vy * sa) * ls,
                c.dy + (vx * sa + vy * ca) * ls),
            sz,
            paint);
      }
    }

    // 4) Logo tamamlanınca parlama
    final gu = _c01((t - 0.80) / 0.20);
    if (gu > 0 && gu < 1) {
      canvas.drawCircle(
          c,
          ls * 0.62,
          Paint()
            ..color = Color.fromRGBO(255, 255, 255, 0.30 * math.sin(math.pi * gu))
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26));
    }
  }

  @override
  bool shouldRepaint(covariant _IntroPainter old) =>
      old.t != t || old.ps != ps || old.c != c || old.ls != ls;
}

class _RingPainter extends CustomPainter {
  final double t;
  _RingPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final op = _c01((t - 0.80) / 0.15);
    if (op <= 0) return;
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    const n = 28;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = Color.fromRGBO(226, 220, 192, 0.8 * op);
    for (var k = 0; k < n; k++) {
      final start = 2 * math.pi * k / n + t * math.pi * 3;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), start,
          2 * math.pi / n * 0.45, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.t != t;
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
          final tw = 0.5 + 0.5 * math.sin(2 * math.pi * (t * 1.2 + (i + j) * 0.19));
          final p = Offset(cx + r * math.cos(-math.pi / 6),
              cy + r * math.sin(-math.pi / 6));
          canvas.drawCircle(
              p,
              7,
              Paint()
                ..color = Color.fromRGBO(255, 255, 255, 0.35 * tw * fade)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
          canvas.drawCircle(p, 2.4,
              Paint()..color = Color.fromRGBO(255, 255, 255, (0.45 + 0.5 * tw) * fade));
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
    wave(0.90, 12, const Color(0x40082B47), 2.0);
    wave(0.94, 10, const Color(0x66061F36), 4.0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FaqList extends StatelessWidget {
  final List<Map<String, dynamic>> items;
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
      onRefresh: onRefresh,
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Center(
                  child: Text('Bu bölüme yakında sorular eklenecek.',
                      style: TextStyle(color: Colors.black54)),
                ),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (c, i) =>
                  FaqTile(item: items[i], accent: accent, icon: icon),
            ),
    );
  }
}

// ---------------- Moderatör (yönetici) bölümü ----------------
const String kGhOwner = 'erbaaram-cloud';
const String kGhRepo = 'erbaa-ram-icerik'; // yalnızca içerik (feed.json + images)
const String kGhBranch = 'main';
const String kTokenKey = 'mod_token';

const Map<String, String> kSections = {
  'announcements': 'Duyurular',
  'faq_ozel_egitim': 'Özel Eğitim',
  'faq_rehberlik': 'Rehberlik',
};

class FeedSnapshot {
  final Map<String, dynamic> feed;
  final String sha;
  FeedSnapshot(this.feed, this.sha);
}

class GhApi {
  final String token;
  GhApi(this.token);

  Map<String, String> get _h => {
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
      };
  String get _base => 'https://api.github.com/repos/$kGhOwner/$kGhRepo';

  String _explain(int code) {
    if (code == 401) return 'Anahtar geçersiz ya da süresi dolmuş (401)';
    if (code == 403 || code == 404) {
      return 'Yetki yok ($code). Anahtarda bu depo için '
          '"Contents: Read and write" izni olmalı';
    }
    if (code == 409 || code == 422) {
      return 'Çakışma ($code). Paneli kapatıp yeniden açın';
    }
    return 'Hata kodu $code';
  }

  Future<bool> canWrite() async {
    final r = await http
        .get(Uri.parse(_base), headers: _h)
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) return false;
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final perm = j['permissions'];
    if (perm is Map && perm['push'] == false) return false;
    return true;
  }

  Future<FeedSnapshot> readFeed() async {
    final r = await http
        .get(Uri.parse('$_base/contents/feed.json?ref=$kGhBranch'),
            headers: _h)
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) {
      throw 'feed.json okunamadı: ${_explain(r.statusCode)}';
    }
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final text = utf8.decode(
        base64Decode((j['content'] as String).replaceAll('\n', '')));
    return FeedSnapshot(
        jsonDecode(text) as Map<String, dynamic>, j['sha'] as String);
  }

  Future<void> putFile(String path, List<int> bytes, String message,
      {String? sha}) async {
    final body = {
      'message': message,
      'content': base64Encode(bytes),
      'branch': kGhBranch,
      if (sha != null) 'sha': sha,
    };
    final r = await http
        .put(Uri.parse('$_base/contents/$path'),
            headers: {..._h, 'Content-Type': 'application/json'},
            body: jsonEncode(body))
        .timeout(const Duration(seconds: 60));
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw '$path yüklenemedi: ${_explain(r.statusCode)}';
    }
  }
}

class ModLogin extends StatefulWidget {
  final void Function(Map<String, dynamic>) onPublished;
  const ModLogin({super.key, required this.onPublished});
  @override
  State<ModLogin> createState() => _ModLoginState();
}

class _ModLoginState extends State<ModLogin> {
  final _tokenC = TextEditingController();
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _tokenC.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final token = _tokenC.text.trim();
    if (token.isEmpty) return;
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final ok = await GhApi(token).canWrite();
      if (!ok) {
        setState(() => _err =
            'Anahtar kabul edilmedi. Doğru kopyaladığınızdan ve anahtarda '
            '"Contents: Read and write" izni olduğundan emin olun.');
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kTokenKey, token);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => ModPanel(
              api: GhApi(token), onPublished: widget.onPublished)));
    } catch (e) {
      if (mounted) setState(() => _err = 'Bağlantı hatası: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moderatör Girişi'),
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Icon(Icons.admin_panel_settings, size: 64, color: kNavy),
        const SizedBox(height: 12),
        const Text(
          'İçerik eklemek için GitHub erişim anahtarınızı (github_pat_ ile '
          'başlar) yapıştırın. Anahtar yalnızca bu telefonda saklanır.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _tokenC,
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
          decoration: const InputDecoration(
              labelText: 'Erişim anahtarı', border: OutlineInputBorder()),
        ),
        if (_err != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_err!, style: const TextStyle(color: Colors.red)),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _login,
          child: _busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Giriş yap'),
        ),
      ]),
    );
  }
}

class _Pick {
  final String name;
  final Uint8List bytes;
  _Pick(this.name, this.bytes);
}

class ModPanel extends StatefulWidget {
  final GhApi api;
  final void Function(Map<String, dynamic>) onPublished;
  const ModPanel({super.key, required this.api, required this.onPublished});
  @override
  State<ModPanel> createState() => _ModPanelState();
}

class _ModPanelState extends State<ModPanel> {
  Map<String, dynamic>? _feed;
  String? _sha;
  String? _loadErr;
  bool _busy = false;
  bool _dirty = false;
  String _section = 'announcements';
  final _titleC = TextEditingController();
  final _bodyC = TextEditingController();
  final _urlC = TextEditingController();
  final List<_Pick> _picked = [];
  int _seq = 0;
  final Map<String, Uint8List> _pending = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleC.dispose();
    _bodyC.dispose();
    _urlC.dispose();
    super.dispose();
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _load() async {
    setState(() => _loadErr = null);
    try {
      final snap = await widget.api.readFeed();
      if (mounted) {
        setState(() {
          _feed = snap.feed;
          _sha = snap.sha;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadErr = e.toString());
    }
  }

  Future<List<_Pick>> _chooseImages() async {
    final xs = await ImagePicker()
        .pickMultiImage(maxWidth: 1600, imageQuality: 85);
    final out = <_Pick>[];
    for (final x in xs) {
      out.add(_Pick(x.name, await x.readAsBytes()));
    }
    return out;
  }

  Future<void> _pick() async {
    final p = await _chooseImages();
    if (p.isNotEmpty) setState(() => _picked.addAll(p));
  }

  String _store(_Pick p) {
    var ext = p.name.split('.').last.toLowerCase();
    if (!['jpg', 'jpeg', 'png', 'webp'].contains(ext)) ext = 'jpg';
    final name = 'm${DateTime.now().millisecondsSinceEpoch}_${_seq++}.$ext';
    _pending['images/$name'] = p.bytes;
    return 'https://raw.githubusercontent.com/$kGhOwner/$kGhRepo/$kGhBranch/images/$name';
  }

  Future<void> _addPhotosTo(int i) async {
    final p = await _chooseImages();
    if (p.isEmpty) return;
    final list =
        List<Map<String, dynamic>>.from(_feed![_section] ?? <dynamic>[]);
    final item = Map<String, dynamic>.from(list[i]);
    final urls = imagesOf(item)..addAll(p.map(_store));
    item['images'] = urls;
    item['image'] = urls.first;
    item['_new'] = true;
    list[i] = item;
    setState(() {
      _feed![_section] = list;
      _dirty = true;
    });
  }

  String _subtitleOf(Map<String, dynamic> item) {
    final n = imagesOf(item).length;
    final photos = n == 0 ? 'Fotoğraf yok' : '$n fotoğraf';
    return item['_new'] == true ? 'Yayınlanmayı bekliyor · $photos' : photos;
  }

  String _titleOf(Map<String, dynamic> item) =>
      (item['title'] ?? item['question'] ?? '') as String;

  void _add() {
    final title = _titleC.text.trim();
    if (title.isEmpty) {
      _toast('Önce bir başlık yazın');
      return;
    }
    final urls = _picked.map(_store).toList();
    final body = _bodyC.text.trim();
    final list =
        List<Map<String, dynamic>>.from(_feed![_section] ?? <dynamic>[]);
    if (_section == 'announcements') {
      list.insert(0, {
        'title': title,
        'date': '',
        'summary': '',
        'content': body,
        'image': urls.isEmpty ? '' : urls.first,
        'images': urls,
        'url': _urlC.text.trim(),
        '_new': true,
      });
    } else {
      list.add({
        'question': title,
        'answer': body,
        'image': urls.isEmpty ? '' : urls.first,
        'images': urls,
        '_new': true,
      });
    }
    setState(() {
      _feed![_section] = list;
      _dirty = true;
      _titleC.clear();
      _bodyC.clear();
      _urlC.clear();
      _picked.clear();
    });
  }

  Future<void> _delete(int i) async {
    final list =
        List<Map<String, dynamic>>.from(_feed![_section] ?? <dynamic>[]);
    final item = list[i];
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Silinsin mi?'),
        content: Text(_titleOf(item)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Sil')),
        ],
      ),
    );
    if (ok != true) return;
    final urls = imagesOf(item);
    _pending.removeWhere((k, _) => urls.any((u) => u.endsWith(k)));
    list.removeAt(i);
    setState(() {
      _feed![_section] = list;
      _dirty = true;
    });
  }

  Map<String, dynamic> _clean(Map<String, dynamic> f) {
    final out = <String, dynamic>{};
    f.forEach((k, v) {
      if (v is List) {
        out[k] = v
            .map((e) =>
                e is Map ? (Map<String, dynamic>.from(e)..remove('_new')) : e)
            .toList();
      } else {
        out[k] = v;
      }
    });
    return out;
  }

  Future<void> _publish() async {
    setState(() => _busy = true);
    try {
      for (final k in _pending.keys.toList()) {
        await widget.api.putFile(k, _pending[k]!, 'Görsel ekle: $k');
        _pending.remove(k);
      }
      final text =
          const JsonEncoder.withIndent('  ').convert(_clean(_feed!));
      await widget.api.putFile(
          'feed.json', utf8.encode(text), 'Güncelle: feed.json',
          sha: _sha);
      final snap = await widget.api.readFeed();
      if (!mounted) return;
      setState(() {
        _feed = snap.feed;
        _sha = snap.sha;
        _dirty = false;
      });
      widget.onPublished(snap.feed);
      _toast('Yayınlandı. Diğer kullanıcılar bir iki dakika içinde görür.');
    } catch (e) {
      if (mounted) _toast('Hata: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(kTokenKey);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final items =
        List<Map<String, dynamic>>.from(_feed?[_section] ?? <dynamic>[]);
    final isAnn = _section == 'announcements';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moderatör Paneli'),
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
              tooltip: 'Çıkış yap',
              icon: const Icon(Icons.logout),
              onPressed: _busy ? null : _logout),
        ],
      ),
      body: _feed == null
          ? Center(
              child: _loadErr == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(_loadErr!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                            onPressed: _load, child: const Text('Tekrar dene')),
                      ]),
                    ),
            )
          : ListView(padding: const EdgeInsets.all(16), children: [
              const Text('Bölüm seçin',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: kSections.entries
                    .map((e) => ChoiceChip(
                          label: Text(e.value),
                          selected: _section == e.key,
                          onSelected: _busy
                              ? null
                              : (_) => setState(() => _section = e.key),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _titleC,
                          decoration: InputDecoration(
                              labelText:
                                  isAnn ? 'Duyuru başlığı' : 'Soru başlığı',
                              border: const OutlineInputBorder()),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _bodyC,
                          minLines: 3,
                          maxLines: 8,
                          decoration: InputDecoration(
                              labelText: isAnn
                                  ? 'Metin (açılınca görünür)'
                                  : 'Cevap metni',
                              alignLabelWithHint: true,
                              border: const OutlineInputBorder()),
                        ),
                        if (isAnn) ...[
                          const SizedBox(height: 10),
                          TextField(
                            controller: _urlC,
                            keyboardType: TextInputType.url,
                            decoration: const InputDecoration(
                                labelText: 'Bağlantı (isteğe bağlı)',
                                border: OutlineInputBorder()),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(children: [
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _pick,
                            icon: const Icon(Icons.image),
                            label: Text(_picked.isEmpty
                                ? 'Görsel seç (birden fazla)'
                                : 'Görsel ekle'),
                          ),
                          if (_picked.isNotEmpty)
                            TextButton(
                                onPressed: () => setState(_picked.clear),
                                child: const Text('Temizle')),
                        ]),
                        if (_picked.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: SizedBox(
                              height: 90,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _picked.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (c, i) => Stack(children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.memory(_picked[i].bytes,
                                        width: 90,
                                        height: 90,
                                        fit: BoxFit.cover),
                                  ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: InkWell(
                                      onTap: () =>
                                          setState(() => _picked.removeAt(i)),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle),
                                        child: const Icon(Icons.close,
                                            size: 16, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ]),
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _add,
                            icon: const Icon(Icons.add),
                            label: Text(
                                '${kSections[_section]} bölümüne ekle'),
                          ),
                        ),
                      ]),
                ),
              ),
              const SizedBox(height: 16),
              Text('${kSections[_section]} içerikleri (${items.length})',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Bu bölümde henüz içerik yok.',
                      style: TextStyle(color: Colors.black54)),
                ),
              for (var i = 0; i < items.length; i++)
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: Icon(
                        items[i]['_new'] == true
                            ? Icons.schedule
                            : Icons.check_circle,
                        color: items[i]['_new'] == true ? kGold : kTeal),
                    title: Text(_titleOf(items[i]),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(_subtitleOf(items[i])),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        tooltip: 'Fotoğraf ekle',
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        onPressed: _busy ? null : () => _addPhotosTo(i),
                      ),
                      IconButton(
                        tooltip: 'Sil',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: _busy ? null : () => _delete(i),
                      ),
                    ]),
                  ),
                ),
              const SizedBox(height: 80),
            ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: kTeal,
                minimumSize: const Size.fromHeight(50)),
            onPressed: (_dirty && !_busy) ? _publish : null,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.cloud_upload),
            label: Text(_busy ? 'Yayınlanıyor...' : 'Güncelle (Yayınla)'),
          ),
        ),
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
      color: const Color(0xFFFFF3CD),
      padding: const EdgeInsets.all(10),
      child: Text(
        'İçerik yüklenemedi, örnek içerik gösteriliyor. '
        'İnternet bağlantınızı kontrol edin.\n($m)',
        style: const TextStyle(fontSize: 12, color: Color(0xFF664D03)),
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  final Widget child;
  const _Backdrop({required this.child});

  static Widget _glow(double size, Color color) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFD9E6F0), Color(0xFFF7FAFC), Color(0xFFE2ECF3)],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        ),
      ),
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment(0.3, 0.2),
              colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)],
            ),
          ),
        ),
      ),
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00103F63), Color(0x1A103F63)],
              stops: [0.6, 1.0],
            ),
          ),
        ),
      ),
      Positioned(top: -90, right: -70, child: _glow(300, const Color(0xCCFFFFFF))),
      Positioned(
          bottom: -120, left: -90, child: _glow(340, const Color(0x401E88A8))),
      Positioned.fill(child: child),
    ]);
  }
}

const String _logoB64 = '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';
