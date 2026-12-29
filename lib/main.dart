import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'landscape.dart';

const github = 'https://github.com/jonasermert';
const gold = Color(0xfff5c451);
const night = Color(0xff10100f);
const day = Color(0xfff8f8f6);
const projects = [
  (
    name: 'Software Factory',
    repo: 'SoftwareFactory',
    stack: 'Dart · Flutter · SQLite · Docker',
    icon: Icons.account_tree_outlined,
    de: 'Ein lokales Dashboard verbindet Aufgaben mit Testläufen und Reviews. So sehe ich vor der Übergabe, welche Version geprüft wurde und wo noch eine Entscheidung fehlt.',
    en: 'A local dashboard connects tasks, tests and reviews. Before a handoff, I can see which revision was checked and what still needs a decision.',
  ),
  (
    name: 'Expensee',
    repo: 'expensee',
    stack: 'JavaScript · React · Firebase · Chart.js',
    icon: Icons.donut_large,
    de: 'Mein Abschlussprojekt bei SuperCode. Buchungen landen in Firestore und ein Ringdiagramm zeigt, wie sich die Ausgaben auf einzelne Kategorien verteilen.',
    en: 'My graduation project at SuperCode. Transactions sync to Firestore and a doughnut chart shows spending by category.',
  ),
  (
    name: 'Blog App',
    repo: 'Blog-App',
    stack: 'Dart · Flutter · Hive · Provider',
    icon: Icons.bookmark_border,
    de: 'Kurze Artikel schreiben, markieren und wiederfinden. Hive speichert die Beiträge direkt im Browser. Dafür ist kein Konto nötig.',
    en: 'Write, bookmark and revisit short articles. Hive keeps posts in the browser so you can start without an account.',
  ),
];
final stats = FutureProvider<Map<String, dynamic>>(
  (ref) async => jsonDecode(await rootBundle.loadString('data/stats.json')),
);

class Dark extends Notifier<bool> {
  @override
  bool build() => true;
  void toggle() => state = !state;
}

final dark = NotifierProvider<Dark, bool>(Dark.new);
final router = GoRouter(
  routes: [
    for (final path in ['/', '/en'])
      GoRoute(
        path: path,
        builder: (context, state) => Portfolio(en: path == '/en'),
      ),
  ],
);
void main() => runApp(const ProviderScope(child: App()));

class App extends ConsumerWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dark);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: gold,
          brightness: d ? Brightness.dark : Brightness.light,
        ).copyWith(
          surface: d ? night : day,
          onSurface: d ? day : night,
          primary: d ? gold : night,
          outlineVariant: d ? Colors.white12 : Colors.black12,
        );
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Jonas Portfolio',
      routerConfig: router,
      theme: ThemeData(
        fontFamily: 'DM Sans',
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
        dividerColor: scheme.outlineVariant,
      ),
    );
  }
}

TextStyle style(
  double size, {
  bool bold = false,
  bool mono = false,
  Color? color,
  double height = 1.3,
}) => TextStyle(
  fontFamily: mono ? 'JetBrains Mono' : 'DM Sans',
  fontSize: size,
  fontVariations: [FontVariation('wght', bold ? 700 : 450)],
  letterSpacing: mono ? 0.45 : -size * .036,
  color: color,
  height: height,
);

class Portfolio extends ConsumerStatefulWidget {
  final bool en;
  const Portfolio({super.key, required this.en});
  @override
  ConsumerState<Portfolio> createState() => _PortfolioState();
}

class _PortfolioState extends ConsumerState<Portfolio> {
  final section = GlobalKey();
  final search = TextEditingController();
  String language = '';
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final en = widget.en;
    String tr(String de, String eng) => en ? eng : de;
    final c = Theme.of(context).colorScheme;
    final fg = c.onSurface, muted = fg.withValues(alpha: .72);
    final info = ref.watch(stats).asData?.value;
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 860;
    final small = w < 600;
    final query = search.text.trim().toLowerCase();
    final matches = projects
        .where(
          (p) =>
              p.stack.startsWith(language) &&
              '${p.name} ${p.repo} ${p.stack} ${p.en} ${p.de}'
                  .toLowerCase()
                  .contains(query),
        )
        .toList();
    Widget label(String s) =>
        Text(s, style: style(12, mono: true, color: muted));
    Widget link(String title, String url, IconData icon) => TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: fg),
      onPressed: () => launchUrl(Uri.parse(url), webOnlyWindowName: '_blank'),
      icon: Icon(icon, size: 17),
      label: Text(title, style: style(15, bold: true)),
    );
    const line = Divider(height: 1);
    final hero = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 9, height: 9, color: gold),
            const SizedBox(width: 10),
            Flexible(
              child: label(
                tr('SOFTWAREENTWICKLER', 'SOFTWARE DEVELOPER') + '  /  ERFURT',
              ),
            ),
          ],
        ),
        const SizedBox(height: 23),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            tr('Hallo, ich bin', 'Hi, I’m'),
            style: style(small ? 44 : 68, bold: true, height: 1.04),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Jonas Ermert.',
            style: style(small ? 54 : 78, bold: true, height: 1.04),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          tr(
            'Ich entwickle Software für Web und Mobile. Für meine eigenen Projekte baue ich auch Werkzeuge, die Tests und Code-Reviews übersichtlicher machen.',
            'I build software for web and mobile. I also make tools that help me keep track of tests and code reviews across my projects.',
          ),
          style: style(small ? 18 : 21, color: muted, height: 1.45),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: night,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 19,
                ),
              ),
              onPressed: () => Scrollable.ensureVisible(
                section.currentContext!,
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOut,
              ),
              label: Text(
                tr('Projekte ansehen', 'View projects'),
                style: style(16, bold: true),
              ),
              icon: const Icon(Icons.arrow_downward, size: 18),
            ),
          ],
        ),
      ],
    );
    final art = AspectRatio(
      aspectRatio: 480 / 330,
      child: CustomPaint(painter: Landscape(fg, c.surface)),
    );
    final input = SizedBox(
      width: small ? double.infinity : 216,
      child: TextField(
        controller: search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          isDense: true,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.search, size: 19),
          hintText: tr('Projekte suchen', 'Search projects'),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  onPressed: () => setState(search.clear),
                  icon: const Icon(Icons.clear, size: 17),
                ),
        ),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1192),
              padding: EdgeInsets.symmetric(horizontal: small ? 18 : 42),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 76,
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: gold,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'JE',
                            style: style(18, bold: true, color: night),
                          ),
                        ),
                        if (w > 480) ...[
                          const SizedBox(width: 12),
                          Text('Jonas Ermert', style: style(20, bold: true)),
                        ],
                        const Spacer(),
                        if (w < 420)
                          IconButton(
                            tooltip: 'GitHub',
                            onPressed: () => launchUrl(Uri.parse(github)),
                            icon: const Icon(Icons.north_east),
                          )
                        else
                          link('GitHub', github, Icons.north_east),
                        TextButton(
                          onPressed: () => context.go(en ? '/' : '/en'),
                          child: Text(
                            en ? 'DE' : 'EN',
                            style: style(14, mono: true, color: fg),
                          ),
                        ),
                        IconButton(
                          tooltip: tr('Design wechseln', 'Toggle theme'),
                          onPressed: ref.read(dark.notifier).toggle,
                          icon: Icon(
                            ref.watch(dark)
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  line,
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: wide ? 64 : 34),
                    child: wide
                        ? Row(
                            children: [
                              Expanded(flex: 53, child: hero),
                              const SizedBox(width: 36),
                              Expanded(flex: 47, child: art),
                            ],
                          )
                        : Column(
                            children: [
                              hero,
                              const SizedBox(height: 28),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 430,
                                ),
                                child: art,
                              ),
                            ],
                          ),
                  ),
                  line,
                  Padding(
                    key: section,
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Wrap(
                      spacing: 18,
                      runSpacing: 16,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          tr('Ausgewählte Projekte', 'Selected projects'),
                          style: style(small ? 28 : 36, bold: true),
                        ),
                        label('0${matches.length} / 03'),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final lang in ['', 'Dart', 'JavaScript'])
                        ChoiceChip(
                          showCheckmark: false,
                          selectedColor: gold,
                          label: Text(
                            lang.isEmpty ? tr('Alle', 'All') : lang,
                            style: style(
                              14,
                              bold: true,
                              color: language == lang ? night : fg,
                            ),
                          ),
                          selected: language == lang,
                          onSelected: (_) => setState(() => language = lang),
                        ),
                      input,
                    ],
                  ),
                  const SizedBox(height: 24),
                  line,
                  if (matches.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: TextButton(
                        onPressed: () => setState(() {
                          language = '';
                          search.clear();
                        }),
                        child: Text(
                          tr(
                            'Keine Treffer · Filter zurücksetzen',
                            'No results · Reset filters',
                          ),
                        ),
                      ),
                    ),
                  for (final p in matches) ...[
                    InkWell(
                      onTap: () => launchUrl(
                        Uri.parse('$github/${p.repo}'),
                        webOnlyWindowName: '_blank',
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 29),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!small) ...[
                              Icon(p.icon, color: c.primary, size: 32),
                              const SizedBox(width: 26),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, style: style(25, bold: true)),
                                  const SizedBox(height: 9),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 720,
                                    ),
                                    child: Text(
                                      en ? p.en : p.de,
                                      style: style(
                                        17,
                                        height: 1.5,
                                        color: muted,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  label(p.stack),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(Icons.north_east),
                          ],
                        ),
                      ),
                    ),
                    line,
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Wrap(
                      spacing: 22,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        link('@jonasermert', github, Icons.north_east),
                        if (info != null) ...[
                          label(
                            '${info["public_repos"]} ' +
                                tr('öffentliche Repos', 'public repos'),
                          ),
                          label(
                            '${info["followers"]} Follower' + (en ? 's' : ''),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
