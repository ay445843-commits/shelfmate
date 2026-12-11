import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../models/library_entry.dart';
import '../providers/library_provider.dart';
import '../services/api_exception.dart';
import '../services/book_api_service.dart';
import '../widgets/book_card.dart';
import '../widgets/error_view.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({super.key, required this.book});
  final Book book;
  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  final _api = BookApiService();
  late Future<String?> _desc;

  @override
  void initState() {
    super.initState();
    _desc = _api.fetchDescription(widget.book.id);
  }

  void _retry() => setState(() => _desc = _api.fetchDescription(widget.book.id));

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final entry = lib.entryFor(widget.book);
    final b = widget.book;

    return Scaffold(
      appBar: AppBar(title: Text(b.title, overflow: TextOverflow.ellipsis)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(
          child: SizedBox(
              height: 260,
              width: 175,
              child: BookCover(book: b, size: 'L')),
        ),
        const SizedBox(height: 16),
        Text(b.title, style: Theme.of(context).textTheme.headlineSmall),
        Text(b.authorsLabel, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          if (b.firstPublishYear != null)
            Chip(label: Text('First published ${b.firstPublishYear}')),
          if (b.pages != null) Chip(label: Text('${b.pages} pages')),
          if (b.rating != null)
            Chip(label: Text('★ ${b.rating!.toStringAsFixed(1)}')),
        ]),
        const SizedBox(height: 12),
        SegmentedButton<ReadingStatus>(
          emptySelectionAllowed: true,
          showSelectedIcon: false,
          segments: [
            for (final s in ReadingStatus.values)
              ButtonSegment(value: s, label: Text(s.label, textAlign: TextAlign.center)),
          ],
          selected: entry == null ? {} : {entry.status},
          onSelectionChanged: (set) {
            if (set.isNotEmpty) lib.setStatus(b, set.first);
          },
        ),
        if (entry != null) ...[
          const SizedBox(height: 12),
          Row(children: [
            const Text('My rating: '),
            for (var i = 1; i <= 5; i++)
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon((entry.myRating ?? 0) >= i ? Icons.star : Icons.star_border,
                    color: Colors.amber),
                onPressed: () => lib.setRating(entry, i),
              ),
            const Spacer(),
            TextButton.icon(
                onPressed: () async {
                  await lib.remove(b);
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove')),
          ]),
        ],
        const Divider(height: 32),
        Text('About', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        FutureBuilder<String?>(
          future: _desc,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()));
            }
            if (snap.hasError) {
              final e = snap.error is ApiException
                  ? snap.error as ApiException
                  : const ApiException(ApiErrorType.server, 'Something went wrong.');
              return SizedBox(height: 220, child: StateMessage.fromError(e, _retry));
            }
            final text = snap.data;
            return Text(text == null || text.isEmpty
                ? 'No description available for this book.'
                : text);
          },
        ),
      ]),
    );
  }
}
