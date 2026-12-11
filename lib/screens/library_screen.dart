import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/library_entry.dart';
import '../providers/library_provider.dart';
import '../widgets/book_card.dart';
import '../widgets/error_view.dart';
import 'book_details_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    return DefaultTabController(
      length: ReadingStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Library'),
          bottom: TabBar(tabs: [
            for (final s in ReadingStatus.values)
              Tab(text: '${s.label} (${lib.byStatus(s).length})'),
          ]),
        ),
        body: lib.error != null
            ? StateMessage(
                icon: Icons.cloud_off,
                title: lib.error!,
                subtitle: 'Check your connection.')
            : TabBarView(children: [
                for (final s in ReadingStatus.values) _Shelf(status: s),
              ]),
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({required this.status});
  final ReadingStatus status;

  @override
  Widget build(BuildContext context) {
    final items = context.watch<LibraryProvider>().byStatus(status);
    if (items.isEmpty) {
      return StateMessage(
          icon: Icons.menu_book_outlined,
          title: 'Nothing here yet',
          subtitle: 'Add books from Discover.');
    }
    return BookGrid(children: [
      for (final e in items)
        BookCard(
          book: e.book,
          badge: e.myRating == null ? null : '★ ${e.myRating}',
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => BookDetailsScreen(book: e.book))),
        ),
    ]);
  }
}
