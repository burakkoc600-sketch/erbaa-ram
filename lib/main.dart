import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

// Haber ve bültenlerin okunacağı JSON adresi (kendi adresinizle değiştirin).
const String kFeedUrl = 'https://raw.githubusercontent.com/burakkoc600-sketch/erbaa-ram/main/feed.json';

void main() => runApp(const RamApp());

class RamApp extends StatelessWidget {
  const RamApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Erbaa RAM Mobil',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF1565C0),
          useMaterial3: true,
        ),
        home: const HomePage(),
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
  try {
    final r = await http
        .get(Uri.parse(kFeedUrl))
        .timeout(const Duration(seconds: 10));
    if (r.statusCode == 200) {
      return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    }
  } catch (_) {}
  return Map<String, dynamic>.from(_sample);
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Erbaa RAM Mobil'),
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.campaign), text: 'Duyurular'),
            Tab(icon: Icon(Icons.help_outline), text: 'Sıkça Sorulan Sorular'),
          ]),
        ),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _feed,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snap.data ?? _sample;
            final news = List<Map<String, dynamic>>.from(
                data['announcements'] ?? data['news'] ?? []);
            final faq = List<Map<String, dynamic>>.from(data['faq'] ?? []);
            return TabBarView(children: [
              RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: news.length,
                  itemBuilder: (_, i) => NewsCard(item: news[i]),
                ),
              ),
              RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: faq.length,
                  itemBuilder: (c, i) => FaqTile(item: faq[i]),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const NewsCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final img = item['image'] as String?;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => NewsDetail(item: item))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (img != null && img.isNotEmpty)
            Image.network(img,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink()),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['title'] ?? '',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(item['date'] ?? '',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Text(item['summary'] ?? ''),
                ]),
          ),
        ]),
      ),
    );
  }
}

class NewsDetail extends StatelessWidget {
  final Map<String, dynamic> item;
  const NewsDetail({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final url = item['url'] as String?;
    return Scaffold(
      appBar: AppBar(title: const Text('Duyuru')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(item['title'] ?? '',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(item['date'] ?? ''),
        const SizedBox(height: 16),
        Text(item['content'] ?? item['summary'] ?? ''),
        if (url != null && url.isNotEmpty) ...[
          const SizedBox(height: 16),
          FilledButton(
              onPressed: () => openUrl(context, url),
              child: const Text('Haberin devamı')),
        ],
      ]),
    );
  }
}

class FaqTile extends StatelessWidget {
  final Map<String, dynamic> item;
  const FaqTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final img = item['image'] as String?;
    final answer = item['answer'] as String? ?? '';
    final title = item['question'] as String? ?? '';
    return Card(
      child: ExpansionTile(
        title: Text(title),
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
                errorBuilder: (_, __, ___) =>
                    const Text('Görsel yüklenemedi'),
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
