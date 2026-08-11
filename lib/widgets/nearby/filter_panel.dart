import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../services/api_service.dart';

class _P {
  static const bg = Color(0xFF16151F);
  static const bgSoft = Color(0xFF1E1D2A);
  static const border = Color(0xFF2A2838);
  static const accent = Color(0xFF534AB7);
  static const accent2 = Color(0xFF6c4fd4);
  static const highlight = Color(0xFFb89eff);
}

class FilterPanel extends StatefulWidget {
  final String initialQuery;
  final TextEditingController radiusController;
  final List<String> skillOptions;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onRadiusChanged;
  final VoidCallback onSearch;
  final bool isSearching;

  const FilterPanel({
    super.key,
    required this.initialQuery,
    required this.radiusController,
    required this.skillOptions,
    required this.onQueryChanged,
    required this.onRadiusChanged,
    required this.onSearch,
    this.isSearching = false,
  });

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  // Unified query controller (replaces separate search + skill fields)
  late final TextEditingController _queryController;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..forward();
    _queryController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _entrance.dispose();
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _entrance,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_entrance.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * -14),
            child: child,
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.06),
                  _P.bg.withOpacity(0.82),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
              boxShadow: [
                BoxShadow(
                  color: _P.accent.withOpacity(0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _P.accent.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        TablerIcons.filter,
                        color: _P.highlight,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Filter posts nearby',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _UnifiedSearchField(
                  controller: _queryController,
                  fallbackOptions: widget.skillOptions,
                  hint: 'Search skills, shops, wanted posts...',
                  onQueryChanged: widget.onQueryChanged,
                ),
                const SizedBox(height: 12),
                _GlassField(
                  controller: widget.radiusController,
                  hint: 'Radius',
                  icon: TablerIcons.ruler_2,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: widget.onRadiusChanged,
                  trailing: const Padding(
                    padding: EdgeInsets.only(right: 14),
                    child: Text(
                      'km',
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _SearchButton(
                  isLoading: widget.isSearching,
                  onTap: widget.onSearch,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  const _GlassField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.onChanged,
    this.trailing,
  });

  @override
  State<_GlassField> createState() => _GlassFieldState();
}

class _GlassFieldState extends State<_GlassField> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: _P.bgSoft.withOpacity(0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _focused ? _P.highlight.withOpacity(0.6) : _P.border,
          width: _focused ? 1.4 : 1,
        ),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: _P.accent.withOpacity(0.25),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Icon(
              widget.icon,
              size: 18,
              color: _focused ? _P.highlight : Colors.white54,
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focus,
              keyboardType: widget.keyboardType,
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
              onChanged: widget.onChanged,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: const TextStyle(
                  color: Colors.white38,
                  fontSize: 13.5,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          if (widget.trailing != null) widget.trailing!,
        ],
      ),
    );
  }
}

/// Skill field that queries the backend for related skills as the user
/// types, debounced, and falls back to the local static list if the
/// request fails or returns nothing. While the field still shows the
/// placeholder "All Skills" value (i.e. nothing has been typed yet), it
/// shows the full common-skills list rather than filtering down to just
/// the literal string "All Skills".
class _SkillAutocompleteField extends StatefulWidget {
  final String initialValue;
  final List<String> fallbackOptions;
  final ValueChanged<String> onSelected;

  const _SkillAutocompleteField({
    required this.initialValue,
    required this.fallbackOptions,
    required this.onSelected,
  });

  @override
  State<_SkillAutocompleteField> createState() =>
      _SkillAutocompleteFieldState();
}

/// Unified field combining free-text search and skill autocomplete. Calls
/// `onQueryChanged` for both typed input and suggestion selection so the
/// upstream consumer treats both the same.
class _UnifiedSearchField extends StatefulWidget {
  final TextEditingController controller;
  final List<String> fallbackOptions;
  final ValueChanged<String> onQueryChanged;
  final String hint;

  const _UnifiedSearchField({
    required this.controller,
    required this.fallbackOptions,
    required this.onQueryChanged,
    required this.hint,
  });

  @override
  State<_UnifiedSearchField> createState() => _UnifiedSearchFieldState();
}

class _UnifiedSearchFieldState extends State<_UnifiedSearchField> {
  final LayerLink _link = LayerLink();
  final FocusNode _focus = FocusNode();
  OverlayEntry? _overlay;
  Timer? _debounce;
  List<String> _suggestions = [];
  bool _loading = false;
  bool _edited = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_handleFocusChange);
    widget.controller.addListener(_handleTyped);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _focus.removeListener(_handleFocusChange);
    widget.controller.removeListener(_handleTyped);
    _focus.dispose();
    super.dispose();
  }

  void _handleTyped() {
    final text = widget.controller.text;
    // Inform parent immediately of typed changes.
    widget.onQueryChanged(text);
    _edited = true;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 320), () {
      _runSearch(text);
    });
  }

  void _handleFocusChange() {
    if (_focus.hasFocus) {
      if (_edited && widget.controller.text.isNotEmpty) {
        _runSearch(widget.controller.text);
      } else {
        _showCommonSkills();
      }
    } else {
      _removeOverlay();
    }
  }

  void _showCommonSkills() {
    setState(() {
      _suggestions = widget.fallbackOptions;
      _loading = false;
    });
    _showOverlay();
  }

  Future<void> _runSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _showCommonSkills();
      return;
    }

    final local = widget.fallbackOptions
        .where((s) => s.toLowerCase().contains(trimmed.toLowerCase()))
        .toList();

    setState(() {
      _suggestions = local;
      _loading = true;
    });
    _showOverlay();

    try {
      final remote = await ApiService.searchSkills(trimmed);
      final merged = <String>{...remote, ...local}.toList();
      if (mounted) {
        setState(() {
          _suggestions = merged;
          _loading = false;
        });
        _showOverlay();
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _select(String value) {
    widget.controller.text = value;
    _edited = false;
    widget.onQueryChanged(value);
    _focus.unfocus();
    _removeOverlay();
  }

  void _showOverlay() {
    _removeOverlay();
    if (!_focus.hasFocus) return;
    final overlay = Overlay.of(context);
    _overlay = OverlayEntry(
      builder: (context) => Positioned(
        width: (context.findRenderObject() as RenderBox?)?.size.width ?? 280,
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          offset: const Offset(0, 54),
          child: _SuggestionDropdown(
            loading: _loading,
            suggestions: _suggestions,
            onTap: _select,
          ),
        ),
      ),
    );
    overlay.insert(_overlay!);
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: _GlassField(
        controller: widget.controller,
        hint: widget.hint,
        icon: TablerIcons.search,
        onChanged: (_) {},
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.controller,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  icon: const Icon(
                    TablerIcons.x,
                    size: 16,
                    color: Colors.white54,
                  ),
                  onPressed: () {
                    widget.controller.clear();
                    widget.onQueryChanged('');
                    _removeOverlay();
                  },
                );
              },
            ),
            IconButton(
              icon: AnimatedRotation(
                turns: _focus.hasFocus ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(
                  TablerIcons.chevron_down,
                  size: 16,
                  color: Colors.white54,
                ),
              ),
              onPressed: () {
                if (_focus.hasFocus) {
                  _focus.unfocus();
                } else {
                  _focus.requestFocus();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SkillAutocompleteFieldState extends State<_SkillAutocompleteField> {
  final LayerLink _link = LayerLink();
  final FocusNode _focus = FocusNode();
  late final TextEditingController _controller;
  OverlayEntry? _overlay;
  Timer? _debounce;
  List<String> _suggestions = [];
  bool _loading = false;

  // True once the user has actually typed something since focusing. Until
  // then we treat the field as "unset" and show the full common-skills
  // list rather than filtering against the placeholder text.
  bool _edited = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focus.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _focus.removeListener(_handleFocusChange);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focus.hasFocus) {
      if (_edited) {
        _runSearch(_controller.text);
      } else {
        _showCommonSkills();
      }
    } else {
      _removeOverlay();
    }
  }

  void _showCommonSkills() {
    setState(() {
      _suggestions = widget.fallbackOptions;
      _loading = false;
    });
    _showOverlay();
  }

  void _onChanged(String value) {
    _edited = true;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 320), () {
      _runSearch(value);
    });
  }

  Future<void> _runSearch(String query) async {
    final trimmed = query.trim();

    // Empty field, or still showing the "All Skills" placeholder verbatim —
    // treat both as "no filter", show everything.
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'all skills') {
      _showCommonSkills();
      return;
    }

    final local = widget.fallbackOptions
        .where((s) => s.toLowerCase().contains(trimmed.toLowerCase()))
        .toList();

    setState(() {
      _suggestions = local;
      _loading = true;
    });
    _showOverlay();

    try {
      // Requires ApiService.searchSkills(query) — GET /skills/search?q=
      final remote = await ApiService.searchSkills(trimmed);
      final merged = <String>{...remote, ...local}.toList();
      if (mounted) {
        setState(() {
          _suggestions = merged;
          _loading = false;
        });
        _showOverlay();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _select(String skill) {
    _controller.text = skill;
    _edited = false;
    widget.onSelected(skill);
    _focus.unfocus();
    _removeOverlay();
  }

  void _showOverlay() {
    _removeOverlay();
    if (!_focus.hasFocus) return;
    final overlay = Overlay.of(context);
    _overlay = OverlayEntry(
      builder: (context) => Positioned(
        width: (context.findRenderObject() as RenderBox?)?.size.width ?? 280,
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          offset: const Offset(0, 54),
          child: _SuggestionDropdown(
            loading: _loading,
            suggestions: _suggestions,
            onTap: _select,
          ),
        ),
      ),
    );
    overlay.insert(_overlay!);
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: _GlassField(
        controller: _controller,
        hint: 'Type a skill (e.g. Electrician)',
        icon: TablerIcons.tools,
        onChanged: _onChanged,
        trailing: IconButton(
          icon: AnimatedRotation(
            turns: _focus.hasFocus ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Icon(
              TablerIcons.chevron_down,
              size: 16,
              color: Colors.white54,
            ),
          ),
          onPressed: () {
            if (_focus.hasFocus) {
              _focus.unfocus();
            } else {
              _focus.requestFocus();
            }
          },
        ),
      ),
    );
  }
}

class _SuggestionDropdown extends StatelessWidget {
  final bool loading;
  final List<String> suggestions;
  final ValueChanged<String> onTap;

  const _SuggestionDropdown({
    required this.loading,
    required this.suggestions,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * -6),
            child: child,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 220),
              decoration: BoxDecoration(
                color: _P.bg.withOpacity(0.94),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _P.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: loading && suggestions.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _P.highlight,
                        ),
                      ),
                    )
                  : suggestions.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'No matching skills',
                        style: TextStyle(color: Colors.white38, fontSize: 13),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: suggestions.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: _P.border.withOpacity(0.6)),
                      itemBuilder: (context, i) {
                        final s = suggestions[i];
                        return InkWell(
                          onTap: () => onTap(s),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 11,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  TablerIcons.tools,
                                  size: 14,
                                  color: _P.highlight,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    s,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const _SearchButton({required this.isLoading, required this.onTap});

  @override
  State<_SearchButton> createState() => _SearchButtonState();
}

class _SearchButtonState extends State<_SearchButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.isLoading ? null : widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_P.accent, _P.accent2]),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: _P.accent.withOpacity(0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: widget.isLoading
                ? const SizedBox(
                    key: ValueKey('loading'),
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Search',
                    key: ValueKey('label'),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
