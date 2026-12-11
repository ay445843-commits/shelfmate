import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/book.dart';

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, this.size = 'M'});
  final Book book;
  final String size;

  @override
  Widget build(BuildContext context) {
    final url = book.coverUrl(size: size);
    return Hero(
      tag: 'cover_${book.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: url == null
            ? Container(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Center(child: Icon(Icons.menu_book, size: 40)))
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2)),
                errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
              ),
      ),
    );
  }
}

class BookCard extends StatelessWidget {
  const BookCard({super.key, required this.book, required this.onTap, this.badge});
  final Book book;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            BookCover(book: book),
            if (badge != null)
              Positioned(
                  top: 6,
                  left: 6,
                  child: Chip(
                      label: Text(badge!, style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact)),
          ]),
        ),
        const SizedBox(height: 6),
        Text(book.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall),
        Text(book.authorsLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}

/// Responsive grid: column count adapts to available width.
class BookGrid extends StatelessWidget {
  const BookGrid({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = (c.maxWidth / 160).floor().clamp(2, 6);
      return GridView.count(
        padding: const EdgeInsets.all(12),
        crossAxisCount: cols,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
        childAspectRatio: 0.55,
        children: children,
      );
    });
  }
}
