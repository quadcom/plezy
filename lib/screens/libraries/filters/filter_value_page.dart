import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../focus/input_mode_tracker.dart';
import '../../../i18n/strings.g.dart';
import '../../../media/library_query.dart';
import '../../../media/media_filter.dart';
import '../../../utils/scroll_utils.dart';
import '../../../widgets/app_icon.dart';
import '../../../widgets/focusable_list_tile.dart';
import 'filter_operator_row.dart';
import 'filter_summary.dart';
import 'filter_text_input.dart';

/// Multi-select page for a field whose values the backend can enumerate.
///
/// Values inside the page OR (`genre=1,2`), and the include/exclude row flips
/// the whole clause when the backend can evaluate the negation. A field is
/// therefore always at most one clause here; ANDing two tags would need two
/// clauses on one field, which no supported backend evaluates for tags the
/// way the user would read it in a single list.
class FilterValuePage extends StatefulWidget {
  final MediaFilter filter;
  final List<MediaFilterValue> values;
  final LibraryFilter? clause;
  final String serverId;
  final String libraryKey;
  final ValueChanged<List<LibraryFilter>> onChanged;
  final FocusNode initialFocusNode;
  final VoidCallback onBack;

  const FilterValuePage({
    super.key,
    required this.filter,
    required this.values,
    required this.clause,
    required this.serverId,
    required this.libraryKey,
    required this.onChanged,
    required this.initialFocusNode,
    required this.onBack,
  });

  @override
  State<FilterValuePage> createState() => _FilterValuePageState();
}

class _FilterValuePageState extends State<FilterValuePage> {
  /// Above this many values a list is unusable without a filter box.
  static const int _searchThreshold = 15;

  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _firstItemKey = GlobalKey();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final next = _searchController.text.trim();
      if (next == _search) return;
      setState(() => _search = next);
    });
    final selected = widget.clause?.values ?? const [];
    if (selected.isEmpty) return;
    final index = widget.values.indexWhere((value) => _idOf(value) == selected.first);
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Offset by the header rows so the first selected value lands in view.
      final headers = widget.filter.supportsExclusion ? 2 : 1;
      scrollToCurrentItem(_scrollController, _firstItemKey, index + headers, isCurrent: () => mounted);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _idOf(MediaFilterValue value) => libraryFilterValueId(value.key, widget.filter.filter);

  bool get _showSearch => widget.values.length > _searchThreshold;

  List<MediaFilterValue> get _visibleValues {
    if (_search.isEmpty) return widget.values;
    final needle = _search.toLowerCase();
    return widget.values.where((value) => value.title.toLowerCase().contains(needle)).toList();
  }

  LibraryFilterOperator get _operator => widget.clause?.op ?? LibraryFilterOperator.is_;

  void _emit(List<String> values, LibraryFilterOperator op) {
    widget.onChanged(values.isEmpty ? const [] : [LibraryFilter(field: widget.filter.filter, op: op, values: values)]);
  }

  void _remember(String id, MediaFilterValue value) => FilterValueNames.remember(
    serverId: widget.serverId,
    libraryKey: widget.libraryKey,
    field: widget.filter.filter,
    value: id,
    title: value.title,
  );

  void _toggle(MediaFilterValue value) {
    final id = _idOf(value);
    final current = widget.clause?.values ?? const <String>[];
    if (widget.filter.singleChoice) {
      // One value at a time: picking another replaces it, picking it again
      // clears the field.
      if (current.contains(id)) {
        _emit(const [], _operator);
        return;
      }
      _remember(id, value);
      _emit([id], _operator);
      return;
    }
    final selected = List<String>.from(current);
    if (!selected.remove(id)) {
      selected.add(id);
      _remember(id, value);
    }
    _emit(selected, _operator);
  }

  /// Ticks every value the typed text matches: "contains" over the list in
  /// one press, so a remote rarely has to tick tags one by one.
  void _selectAllVisible(List<MediaFilterValue> visible) {
    final selected = List<String>.from(widget.clause?.values ?? const []);
    for (final value in visible) {
      final id = _idOf(value);
      if (selected.contains(id)) continue;
      selected.add(id);
      _remember(id, value);
    }
    _emit(selected, _operator);
  }

  /// What the mic heard: filter the list by it.
  void _onVoiceText(String text) {
    if (_search != text.trim()) setState(() => _search = text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.clause?.values ?? const <String>[];
    final visible = _visibleValues;
    final autofocusFirst = InputModeTracker.isKeyboardMode(context);
    final showOperatorRow = widget.filter.supportsExclusion;
    final single = widget.filter.singleChoice;
    final unticked = visible.where((value) => !selected.contains(_idOf(value))).length;
    final showSelectAll = !single && _search.isNotEmpty && visible.length > 1 && unticked > 0;
    final headerCount = 1 + (showOperatorRow ? 1 : 0) + (showSelectAll ? 1 : 0);
    final list = ListView.builder(
      controller: _scrollController,
      primary: false,
      shrinkWrap: !_showSearch,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: visible.length + headerCount,
      itemBuilder: (context, index) {
        if (index == 0) {
          return FilterClearRow(
            key: _firstItemKey,
            selected: selected.isEmpty,
            focusNode: widget.initialFocusNode,
            autofocus: autofocusFirst,
            showRadio: single,
            onPressed: () => _emit(const [], LibraryFilterOperator.is_),
          );
        }
        if (showOperatorRow && index == 1) {
          return FilterIncludeExcludeRow(
            filter: widget.filter,
            operator: _operator,
            onChanged: (op) => _emit(selected, op),
          );
        }
        if (showSelectAll && index == headerCount - 1) {
          return FocusableListTile(
            key: const ValueKey('filter-select-all-matches'),
            leading: const AppIcon(Symbols.done_all_rounded, fill: 1),
            title: Text(t.libraries.advancedFilters.selectAllMatches(count: visible.length.toString())),
            onTap: () => _selectAllVisible(visible),
          );
        }
        final value = visible[index - headerCount];
        final id = _idOf(value);
        if (single) {
          final isSelected = selected.contains(id);
          return FocusableListTile(
            leading: AppIcon(filterRadioIcon(isSelected), fill: 1),
            title: Text(value.title),
            selected: isSelected,
            onTap: () => _toggle(value),
          );
        }
        final subtitle = value.subtitle;
        return FocusableCheckboxListTile(
          value: selected.contains(id),
          onChanged: (_) => _toggle(value),
          title: Text(value.title),
          subtitle: subtitle == null ? null : Text(subtitle),
        );
      },
    );

    if (!_showSearch) return list;

    // Deliberately filling: the list refilters as the user types, and a
    // content-sized sheet would drag the search field up and down under the
    // caret on every keystroke (same reason as SubtitleSearchSheet).
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: FilterTextInput(
            controller: _searchController,
            onVoiceText: _onVoiceText,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const AppIcon(Symbols.search_rounded, fill: 1, size: 20),
              hintText: t.libraries.advancedFilters.searchValues,
              border: const OutlineInputBorder(),
            ),
            onBack: widget.onBack,
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(child: Text(t.libraries.advancedFilters.noValues))
              : Scrollbar(controller: _scrollController, child: list),
        ),
      ],
    );
  }
}
