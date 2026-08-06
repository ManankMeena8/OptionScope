import 'package:flutter/material.dart';
import 'package:frontend/utils/validators.dart';

class TickerSearchBar extends StatefulWidget {
  const TickerSearchBar({
    super.key,
    required this.onSubmit,
    this.hintText = 'Search ticker (e.g. AAPL, SPY)',
    this.initialValue,
  });

  final ValueChanged<String> onSubmit;
  final String hintText;
  final String? initialValue;

  @override
  State<TickerSearchBar> createState() => _TickerSearchBarState();
}

class _TickerSearchBarState extends State<TickerSearchBar> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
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
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(
        hintText: widget.hintText,
        errorText: _errorText,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: IconButton(
          tooltip: 'Analyze',
          onPressed: _submit,
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
      ),
      onSubmitted: (_) => _submit(),
      onChanged: (_) {
        if (_errorText != null) {
          setState(() => _errorText = null);
        }
      },
    );
  }
}
