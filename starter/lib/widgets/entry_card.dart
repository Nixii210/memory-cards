import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';

import 'highlighted_text.dart';

class EntryCard extends StatelessWidget {
  final Entry entry;
  final String searchQuery;
  final VoidCallback? onTap;

  const EntryCard({
    super.key,
    required this.entry,
    this.searchQuery = '',
    this.onTap,
  });

  Color _tagColor(String tag) {
    const colors = {
      'Travel': Colors.blue,
      'Food': Colors.orange,
      'Erasmus': Colors.purple,
      'Ideas': Colors.green,
      'Culture': Colors.red,
      'Other': Colors.grey,
    };
    return colors[tag] ?? Colors.grey;
  }

  // Photo, or a grey placeholder if the file no longer exists
  Widget _buildPhoto() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        File(entry.imagePath!),
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 160,
            width: double.infinity,
            color: Colors.grey.shade300,
            child: const Icon(
              Icons.broken_image_outlined,
              size: 48,
              color: Colors.grey,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasText = entry.text.trim().isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias, // keeps the tap ripple inside the corners
      elevation: 4,
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo (Stage 5, Track A)
              if (entry.imagePath != null) ...[
                _buildPhoto(),
                const SizedBox(height: 8),
              ],

              // Title: max 2 lines, then "..." (now with highlighting)
              HighlightedText(
                text: entry.title,
                query: searchQuery,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 4),

              // Date: on its own row below the title, aligned to the right
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  DateFormat('d MMM yyyy').format(entry.date),
                  style: textTheme.bodySmall?.copyWith(color: Colors.black54),
                ),
              ),
              const SizedBox(height: 8),

              // Text, or a grey "No description" (now with highlighting)
              HighlightedText(
                text: hasText ? entry.text : 'No description',
                // Don't highlight the "No description" placeholder
                query: hasText ? searchQuery : '',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: hasText
                    ? textTheme.bodyMedium?.copyWith(color: Colors.black87)
                    : textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),

              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: entry.tags.map((tag) {
                    return Chip(
                      label: Text(tag),
                      backgroundColor: _tagColor(tag).withValues(alpha: 0.2),
                      side: BorderSide(color: _tagColor(tag)),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}