import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import 'edit_entry_screen.dart';

class EntryDetailScreen extends StatefulWidget {
  final Entry entry;
  final ValueChanged<Entry>? onEdited;

  const EntryDetailScreen({super.key, required this.entry, this.onEdited});

  @override
  State<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends State<EntryDetailScreen> {
  late Entry _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => EditEntryScreen(entry: _entry)),
    );
    if (updated == null) return;

    setState(() => _entry = updated); // show the new version here
    widget.onEdited?.call(updated); // and let the home screen save it
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasText = _entry.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: _edit,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full photo
            if (_entry.imagePath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_entry.imagePath!),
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
              _entry.title,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 4),

            // Date
            Text(
              DateFormat('EEEE, d MMMM yyyy').format(_entry.date),
              style: textTheme.bodySmall?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 16),

            // Full text (no line limit)
            Text(
              hasText ? _entry.text : 'No description',
              style: hasText
                  ? textTheme.bodyLarge
                  : textTheme.bodyLarge?.copyWith(
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),

            // Tags
            if (_entry.tags.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children:
                _entry.tags.map((tag) => Chip(label: Text(tag))).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}