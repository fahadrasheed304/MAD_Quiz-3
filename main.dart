import 'package:flutter/material.dart';

void main() => runApp(FlashcardApp());

class Flashcard {
  String question;
  String answer;
  bool learned;
  Flashcard(this.question, this.answer, {this.learned = false});
}

class FlashcardApp extends StatefulWidget {
  @override
  _FlashcardAppState createState() => _FlashcardAppState();
}

class _FlashcardAppState extends State<FlashcardApp> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  List<Flashcard> flashcards = [
    Flashcard("What is Flutter?", "An open-source UI toolkit by Google."),
    Flashcard("What language does Flutter use?", "Dart."),
    Flashcard("What is a Widget?", "A basic building block of UI in Flutter."),
  ];

  List<Flashcard> learnedCards = [];

  Future<void> _refreshList() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      flashcards = [
        Flashcard("What is a StatefulWidget?", "A widget with mutable state."),
        Flashcard("What is a StatelessWidget?", "A widget with immutable state."),
        Flashcard("What is setState()?", "Used to rebuild UI when state changes."),
      ];
      learnedCards.clear();
    });
  }

  void _addNewCard() {
    final newCard = Flashcard("New Question", "This is the answer.");
    flashcards.insert(0, newCard);
    _listKey.currentState?.insertItem(0,
        duration: const Duration(milliseconds: 400));
  }

  void _removeCard(int index) {
    final removedItem = flashcards[index];
    flashcards.removeAt(index);
    learnedCards.add(removedItem);

    _listKey.currentState?.removeItem(
      index,
          (context, animation) => SizeTransition(
        sizeFactor: animation,
        child: FlashcardTile(card: removedItem),
      ),
      duration: const Duration(milliseconds: 300),
    );

    setState(() {}); // triggers progress update
  }

  double get progress => flashcards.isEmpty
      ? 1
      : learnedCards.length / (flashcards.length + learnedCards.length);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashcards',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: RefreshIndicator(
          onRefresh: _refreshList,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                pinned: true,
                expandedHeight: 150,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding:
                  const EdgeInsetsDirectional.only(start: 16, bottom: 16),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Learned: ${learnedCards.length} / ${flashcards.length + learnedCards.length}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation(Colors.greenAccent),
                        ),
                      ),
                    ],
                  ),
                  background: Container(
                    color: Colors.blueAccent,
                    child: const Center(
                      child: Text(
                        "Flashcards App",
                        style: TextStyle(
                            fontSize: 22,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
              SliverFillRemaining(
                child: AnimatedList(
                  key: _listKey,
                  initialItemCount: flashcards.length,
                  itemBuilder: (context, index, animation) {
                    if (index >= flashcards.length) return const SizedBox.shrink();
                    final card = flashcards[index];
                    return SizeTransition(
                      sizeFactor: animation,
                      child: Dismissible(
                        key: UniqueKey(),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) => _removeCard(index),
                        background: Container(
                          color: Colors.green,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.check, color: Colors.white),
                        ),
                        child: FlashcardTile(card: card),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _addNewCard,
          icon: const Icon(Icons.add),
          label: const Text("Add"),
        ),
      ),
    );
  }
}

class FlashcardTile extends StatefulWidget {
  final Flashcard card;
  const FlashcardTile({required this.card});

  @override
  State<FlashcardTile> createState() => _FlashcardTileState();
}

class _FlashcardTileState extends State<FlashcardTile> {
  bool showAnswer = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(
          showAnswer ? widget.card.answer : widget.card.question,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: Icon(
          showAnswer ? Icons.visibility_off : Icons.visibility,
          color: Colors.blueAccent,
        ),
        onTap: () {
          setState(() {
            showAnswer = !showAnswer;
          });
        },
      ),
    );
  }
}
