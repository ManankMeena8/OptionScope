import 'package:flutter/material.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/validators.dart';

class TickerSearchBar extends StatefulWidget {
  const TickerSearchBar({
    super.key,
    required this.onSubmit,
    this.hintText = 'Search ticker (e.g. AAPL, SPY, TSLA)',
    this.initialValue,
    this.autofocus = false,
  });

  final ValueChanged<String> onSubmit;
  final String hintText;
  final String? initialValue;
  final bool autofocus;

  @override
  State<TickerSearchBar> createState() => _TickerSearchBarState();
}

class _TickerSearchBarState extends State<TickerSearchBar> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  String? _errorText;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode = FocusNode()..addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final error = Validators.ticker(_controller.text);
    setState(() => _errorText = error);
    if (error != null) return;
    widget.onSubmit(Validators.normalizeTicker(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: AppRadii.control,
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : const [],
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        textCapitalization: TextCapitalization.characters,
        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: widget.hintText,
          errorText: _errorText,
          prefixIcon: Icon(
            Icons.search_rounded,
            color: _focused
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                minimumSize: const Size(44, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(borderRadius: AppRadii.chip),
              ),
              child: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          filled: true,
          fillColor: isDark ? AppColors.slate.withValues(alpha: 0.55) : Colors.white,
        ),
        onSubmitted: (_) => _submit(),
        onChanged: (_) {
          if (_errorText != null) {
            setState(() => _errorText = null);
          }
        },
      ),
    );
  }
}
