import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/book_card.dart';
import '../widgets/error_view.dart';

import 'book_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SearchProvider>();
    final lib = context.watch<LibraryProvider>();

    final body = switch (s.state) {
      SearchState.idle => const StateMessage(
          icon: Icons.travel_explore,
          title: 'Search millions of books',
          subtitle: 'Try a title, author or subject.'),
      SearchState.loading => const Center(child: CircularProgressIndicator()),
      SearchState.empty => const StateMessage(
          icon: Icons.search_off,
          title: 'No books found',
          subtitle: 'Try a different search.'),
      SearchState.error => StateMessage.fromError(s.error!, s.retry),
      SearchState.success => BookGrid(
          children: [
            for (final b in s.results)
              BookCard(
                book: b,
                badge: lib.entryFor(b)?.status.label,
                onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      transitionDuration: const Duration(milliseconds: 300),
                      pageBuilder: (_, a, __) => FadeTransition(
                          opacity: a, child: BookDetailsScreen(book: b)),
                    )),
              ),
          ],
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SearchBar(
            controller: _ctrl,
            hintText: 'Search books…',
            leading: const Icon(Icons.search),
            onSubmitted: (q) => context.read<SearchProvider>().search(q),
          ),
        ),
      ),
      body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: KeyedSubtree(key: ValueKey(s.state), child: body)),
    );
  }
}
