import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../focus/input_mode_tracker.dart';
import '../../../i18n/strings.g.dart';
import '../../../media/library_query.dart';
import '../../../media/media_filter.dart';
import '../../../utils/app_logger.dart';
import '../../../widgets/app_icon.dart';
import '../../../widgets/focusable_list_tile.dart';
import 'filter_operator_row.dart';
import 'filter_summary.dart';
import 'filter_text_input.dart';

/// Looks up server values by a typed or spoken name.
typedef FilterValueSearch = Future<List<MediaFilterValue>> Function(MediaFilter filter, String term);

/// Typed lookup for a field with too many values to list, such as actors
/// (PLAN_SHA_114 stage 2): type or say part of a name, tick who you mean.
///
/// People already picked stay at the top, ticked, whatever the search shows,
/// so a selection can always be undone from here. A search waits for a pause
/// in typing and two letters, so typing a name is a request or two, not one
/// per key.
class FilterSearchPage extends StatefulWidget {
  final MediaFilter filter;
  final LibraryFilter? clause;
  final String serverId;
  final String libraryKey;
  final FilterValueSearch? search;
  final ValueChanged<List<LibraryFilter>> onChanged;
  final FocusNode initialFocusNode;
  final VoidCallback onBack;

  /// A line under the box, e.g. that picking here clears another field.
  final String? note;

  const FilterSearchPage({
    super.key,
    required this.filter,
    required this.clause,
    required this.serverId,
    required this.libraryKey,
    required this.search,
    required this.onChanged,
    required this.initialFocusNode,
    required this.onBack,
    this.note,
  });

  @override
  State<FilterSearchPage> createState() => _FilterSearchPageState();
}

class _FilterSearchPageState extends State<FilterSearchPage> {
  static const int _minLetters = 2;
  static const Duration _debounce = Duration(milliseconds: 400);

  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounceTimer;
  int _generation = 0;
  String _term = '';
  bool _searching = false;
  bool _failed = false;
  List<MediaFilterValue> _results = const [];

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _generation++;
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onTextChanged(String text, {bool now = false}) {
    final term = text.trim();
    if (term == _term && !now) return;
    _debounceTimer?.cancel();
    final generation = ++_generation;
    setState(() {
      _term = term;
      _failed = false;
      if (term.length < _minLetters) {
        _results = const [];
        _searching = false;
      } else {
        _searching = true;
      }
    });
    if (term.length < _minLetters) return;
    if (now) {
      unawaited(_run(term, generation));
    } else {
      _debounceTimer = Timer(_debounce, () => unawaited(_run(term, generation)));
    }
  }

  Future<void> _run(String term, int generation) async {
    final search = widget.search;
    if (search == null) {
      if (mounted && generation == _generation) setState(() => _searching = false);
      return;
    }
    try {
      final results = await search(widget.filter, term);
      if (!mounted || generation != _generation) return;
      setState(() {
        _results = results;
        _searching = false;
      });
    } catch (e, st) {
      if (!mounted || generation != _generation) return;
      appLogger.w('Filter search for ${widget.filter.filter} failed', error: e, stackTrace: st);
      setState(() {
        _results = const [];
        _searching = false;
        _failed = true;
      });
    }
  }

  List<String> get _selected => widget.clause?.values ?? const [];

  void _toggle(String id, String title) {
    final selected = List<String>.from(_selected);
    if (!selected.remove(id)) {
      selected.add(id);
      FilterValueNames.remember(
        serverId: widget.serverId,
        libraryKey: widget.libraryKey,
        field: widget.filter.filter,
        value: id,
        title: title,
      );
    }
    widget.onChanged(selected.isEmpty ? const [] : [LibraryFilter(field: widget.filter.filter, values: selected)]);
  }

  String _nameOf(String id) =>
      FilterValueNames.maybeLookup(
        serverId: widget.serverId,
        libraryKey: widget.libraryKey,
        field: widget.filter.filter,
        value: id,
      ) ??
      id;

  String? get _status {
    if (_searching) return null;
    if (_failed) return t.libraries.advancedFilters.searchFailed;
    if (_term.length < _minLetters) return t.libraries.advancedFilters.searchMinLetters;
    if (_results.isEmpty) return t.libraries.advancedFilters.noMatches;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final others = _results.where((value) => !selected.contains(value.key)).toList();
    final autofocusFirst = InputModeTracker.isKeyboardMode(context);
    final status = _status;
    final note = widget.note;

    final rows = <Widget>[
      FilterClearRow(
        selected: selected.isEmpty,
        focusNode: widget.initialFocusNode,
        autofocus: autofocusFirst,
        onPressed: () => widget.onChanged(const []),
      ),
      for (final id in selected)
        FocusableCheckboxListTile(value: true, onChanged: (_) => _toggle(id, _nameOf(id)), title: Text(_nameOf(id))),
      for (final value in others)
        FocusableCheckboxListTile(
          value: false,
          onChanged: (_) => _toggle(value.key, value.title),
          title: Text(value.title),
        ),
    ];

    // Filling, like the value page with its search box: the list changes as
    // the viewer types, and a content-sized sheet would move the box.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: FilterTextInput(
            controller: _controller,
            onChanged: _onTextChanged,
            onSubmitted: (text) => _onTextChanged(text, now: true),
            onVoiceText: (text) => _onTextChanged(text, now: true),
            onBack: widget.onBack,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const AppIcon(Symbols.search_rounded, fill: 1, size: 20),
              hintText: t.libraries.advancedFilters.searchPeople,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(note, style: Theme.of(context).textTheme.bodySmall),
          ),
        if (_searching) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
        Expanded(
          child: Scrollbar(
            controller: _scrollController,
            child: ListView(
              controller: _scrollController,
              primary: false,
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                ...rows,
                if (status != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(status, textAlign: TextAlign.center),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
