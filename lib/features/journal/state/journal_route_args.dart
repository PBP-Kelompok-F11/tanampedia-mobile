import 'package:tanampedia/features/journal/data/journal_repository.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';

class JournalRouteArgs {
  const JournalRouteArgs({
    required this.controller,
    this.journal,
    this.entry,
  });

  final JournalController controller;
  final PlantJournal? journal;
  final JournalEntry? entry;
}

class JournalDeleteRouteArgs {
  const JournalDeleteRouteArgs({required this.title, required this.message});

  final String title;
  final String message;
}
