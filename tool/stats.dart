import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()..connectionTimeout = Duration(seconds: 12);
  try {
    final req = await client.getUrl(
      Uri.https('api.github.com', '/users/jonasermert'),
    );
    req.headers.set('User-Agent', 'jonas-portfolio');
    final res = await req.close().timeout(Duration(seconds: 20));
    if (res.statusCode != 200) throw HttpException('GitHub ${res.statusCode}');
    final data = jsonDecode(await res.transform(utf8.decoder).join());
    final stats = {
      for (final key in ['public_repos', 'followers']) key: data[key] as int,
    };
    File('data/stats.json').writeAsStringSync(jsonEncode(stats));
  } finally {
    client.close(force: true);
  }
}
