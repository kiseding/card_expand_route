import 'package:card_expand_route/card_expand_route.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/detail/:id',
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) => expandablePage(
        state.pageKey,
        DetailScreen(id: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/plain',
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) => expandablePage(
        state.pageKey,
        const PlainScreen(),
        expandFromCard: false,
        fullWidthSwipe: true,
      ),
    ),
  ],
);

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'card_expand_route demo',
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
    routerConfig: appRouter,
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Card expand demo')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Tap a card — it grows into the full-screen page. '
          'Swipe from the left edge to collapse it back.',
        ),
        const SizedBox(height: 16),
        for (var i = 1; i <= 6; i++) ...[
          _DemoCard(index: i),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => context.push('/plain'),
          child: const Text('Plain page (no card morph)'),
        ),
      ],
    ),
  );
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final key = GlobalKey();
    return CardExpandSourceVisibility(
      sourceKey: key,
      child: RepaintBoundary(
        key: key,
        child: GestureDetector(
          onTap: () async {
            await captureCardExpandOrigin(context);
            if (context.mounted) context.push('/detail/$index');
          },
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Card $index', style: const TextStyle(fontSize: 20)),
            ),
          ),
        ),
      ),
    );
  }
}

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Detail $id')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Expanded from card $id', style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 16),
          const Text('Swipe from the left edge to go back.'),
        ],
      ),
    ),
  );
}

class PlainScreen extends StatelessWidget {
  const PlainScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Plain page')),
    body: const Center(
      child: Text('Full-width swipe enabled, no card morph.'),
    ),
  );
}
