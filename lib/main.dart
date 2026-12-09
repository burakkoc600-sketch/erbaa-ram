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

// Sıcak Kum & Orman Yeşili renkleri
const Color kNavy = Color(0xFF14532D);
const Color kSteel = Color(0xFF3F6A4E);
const Color kOlive = Color(0xFF7A6F58);
const Color kBg = Color(0xFFF7F6F2);
const Color kTeal = Color(0xFF1E7140);
const Color kGold = Color(0xFFD97706);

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

class _HomePageState extends State<HomePage> {
  late Future> _feed = loadFeed();

  Future<void> _refresh() async {
    setState(() => _feed = loadFeed());
    await _feed;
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
          flexibleSpace: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0E3B20), Color(0xFF1F6E40)],
              ),
            ),
          ),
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
                        color: Color(0xFFEBD9B5))),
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
              color: Color(0xFFFCFBF7),
              boxShadow: [
                BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, -2))
              ],
            ),
            child: Row(children: [
              SizedBox(
                width: 72,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kTeal),
                  onPressed: () => openUrl(context, 'tel:03567156625'),
                  child: const Icon(Icons.phone),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: kGold, foregroundColor: Colors.white),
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
            child: FutureBuilder>(
          future: _feed,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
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
    final img = item['image'] as String?;
    final url = item['url'] as String?;
    final date = item['date'] as String? ?? '';
    final body = (item['content'] ?? item['summary'] ?? '') as String;
    final hasImg = img != null && img.isNotEmpty;
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      shadowColor: const Color(0x6614532D),
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => setState(() => _open = !_open),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 200,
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
                    colors: [Color(0x00000000), Color(0xCC0B2615)],
                    stops: [0.35, 1.0],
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
                                  color: Color(0xFF27272A))),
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
      this.accent = kTeal,
      this.icon = Icons.help_outline});

  @override
  Widget build(BuildContext context) {
    final img = item['image'] as String?;
    final answer = item['answer'] as String? ?? '';
    final title = item['question'] as String? ?? '';
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: const Color(0x5514532D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withAlpha(90)),
      ),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 10),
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
            style: const TextStyle(fontWeight: FontWeight.w600, color: kNavy)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (answer.isNotEmpty) Text(answer),
          if (img != null && img.isNotEmpty) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ImageViewer(url: img, title: title))),
              child: Image.network(
                img,
                loadingBuilder: (c, child, p) => p == null
                    ? child
                    : const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator())),
                errorBuilder: (_, __, ___) => const Text('Görsel yüklenemedi'),
              ),
            ),
            const SizedBox(height: 6),
            const Text('Büyütmek için görsele dokunun',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ],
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
      appBar: AppBar(title: Text(title, style: const TextStyle(fontSize: 16))),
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

class _SplashPageState extends
