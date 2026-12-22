import 'package:flutter/material.dart';

void main() => runApp(const MediaApp());

const headline =
    'Türkçe: ığüşöç — uzun bir başlık alanın sınırında nasıl görünür?';

Widget firstFrame(
  BuildContext context,
  Widget child,
  int? frame,
  bool synchronous,
) {
  if (synchronous || frame != null) return child;
  return const Center(child: Text('Görsel hazırlanıyor'));
}

class MediaApp extends StatefulWidget {
  const MediaApp({super.key});

  @override
  State<MediaApp> createState() => _MediaAppState();
}

class _MediaAppState extends State<MediaApp> {
  bool broken = false;
  bool cover = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(fontFamily: 'LessonRoboto'),
      home: Scaffold(
        appBar: AppBar(title: const Text('Metin ve görsel')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 240,
                child: Text(
                  headline,
                  key: ValueKey('headline'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  semanticsLabel: headline,
                  style: TextStyle(
                    fontFamily: 'LessonRoboto',
                    fontFamilyFallback: ['sans-serif'],
                    fontSize: 24,
                    fontWeight: FontWeight.w400,
                    height: 1.3,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(cover ? 'cover: kırpma' : 'contain: tamamı'),
            Center(
              child: SizedBox(
                width: 200,
                height: 160,
                child: ColoredBox(
                  color: Colors.grey,
                  child: Image.asset(
                    broken
                        ? 'assets/images/broken.png'
                        : 'assets/images/banner.png',
                    key: ValueKey(broken),
                    width: 200,
                    height: 160,
                    fit: cover ? BoxFit.cover : BoxFit.contain,
                    semanticLabel:
                        'Sol yarısı turkuaz, sağ yarısı sarı dikdörtgen',
                    frameBuilder: firstFrame,
                    errorBuilder: (context, error, stackTrace) =>
                        const Center(child: Text('Görsel açılamadı')),
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => cover = !cover),
              child: const Text('Sığdırmayı değiştir'),
            ),
            TextButton(
              onPressed: () => setState(() => broken = !broken),
              child: Text(broken ? 'Görseli onar' : 'Bozuk görseli dene'),
            ),
            const Text('Tam başlık: $headline'),
          ],
        ),
      ),
    );
  }
}
