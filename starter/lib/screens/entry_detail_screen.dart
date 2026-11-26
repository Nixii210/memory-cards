import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';

class EntryDetailScreen extends StatelessWidget {
  final Entry entry;

  const EntryDetailScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasText = entry.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Memory')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full photo
            if (entry.imagePath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(entry.imagePath!),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.broken_image_outlined, size: 48),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Full title (no line limit)
            Text(
              entry.title,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 4),

            // Date
            Text(
              DateFormat('EEEE, d MMMM yyyy').format(entry.date),
              style: textTheme.bodySmall?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 16),

            // Full text (no line limit)
            Text(
              hasText ? entry.text : 'No description',
              style: hasText
                  ? textTheme.bodyLarge
                  : textTheme.bodyLarge?.copyWith(
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),

            // Tags
            if (entry.tags.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: entry.tags.map((tag) => Chip(label: Text(tag))).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}