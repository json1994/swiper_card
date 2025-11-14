import 'package:example/example_candidate_model.dart';
import 'package:example/example_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Example(),
    ),
  );
}

class Example extends StatefulWidget {
  const Example({
    super.key,
  });

  @override
  State<Example> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<Example> {
  final CardSwiperController controller = CardSwiperController();
  final items = <Widget>[];
  int page = 1;
  bool loading = false;
  static const pageSize = 5;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('加载中...')),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Flexible(
              child: CardSwiper(
                controller: controller,
                cardsCount: items.length,
                isLoop: false,
                numberOfCardsDisplayed: 3,
                backCardOffset: const Offset(0, 0),
                padding: const EdgeInsets.all(24.0),
                emptyBuilder: (context) => const Center(child: Text('加载中...')),
                cardBuilder: (context, index, h, v) {
                  print("h: $h, v:$v");
                  return items[index];
                },
                onSwipe: (prev, curr, dir) {
                  // final nearEnd = prev >= items.length - 1;
                  // if (nearEnd && !loading) {
                  //   _loadPage(page + 1);
                  //   page += 1;
                  // }
                  return true;
                },
                onEnd: () async {
                  if (!loading) {
                    final oldLength = items.length;
                    await _loadPage(page + 1);
                    page += 1;
                    if (items.length > oldLength) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        controller.moveTo(oldLength);
                      });
                    }
                  }
                },
                onUndo: _onUndo,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FloatingActionButton(
                    onPressed: controller.undo,
                    child: const Icon(Icons.rotate_left),
                  ),
                  FloatingActionButton(
                    onPressed: () => controller.swipe(CardSwiperDirection.left),
                    child: const Icon(Icons.keyboard_arrow_left),
                  ),
                  FloatingActionButton(
                    onPressed: () =>
                        controller.swipe(CardSwiperDirection.right),
                    child: const Icon(Icons.keyboard_arrow_right),
                  ),
                  FloatingActionButton(
                    onPressed: () => controller.swipe(CardSwiperDirection.top),
                    child: const Icon(Icons.keyboard_arrow_up),
                  ),
                  FloatingActionButton(
                    onPressed: () =>
                        controller.swipe(CardSwiperDirection.bottom),
                    child: const Icon(Icons.keyboard_arrow_down),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadPage(page);
  }

  Future<void> _loadPage(int next) async {
    if (loading) return;
    loading = true;
    final newData = await fetchPage(next);
    items.addAll(newData);
    setState(() {});
    loading = false;
  }

  Future<List<Widget>> fetchPage(int next) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final start = (next - 1) * pageSize;
    const colors = [
      [Color(0xFFFF3868), Color(0xFFFFB49A)],
      [Color(0xFF736EFE), Color(0xFF62E4EC)],
      [Color(0xFF2F80ED), Color(0xFF56CCF2)],
      [Color(0xFF0BA4E0), Color(0xFFA9E4BD)],
    ];
    return List.generate(pageSize, (i) {
      final idx = start + i;
      final c = ExampleCandidateModel(
        name: 'Item $idx',
        job: 'Job $idx',
        city: 'City $idx',
        color: colors[idx % colors.length].map((e) => e as Color).toList(),
      );
      return ExampleCard(c);
    });
  }

  bool _onUndo(
    int? previousIndex,
    int currentIndex,
    CardSwiperDirection direction,
  ) {
    debugPrint(
      'The card $currentIndex was undod from the ${direction.name}',
    );
    return true;
  }
}

