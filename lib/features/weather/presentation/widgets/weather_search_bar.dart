import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/responsive_layout.dart';

class WeatherSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onSearch;

  const WeatherSearchBar({
    super.key,
    required this.controller,
    required this.onSearch,
  });

  @override
  State<WeatherSearchBar> createState() => _WeatherSearchBarState();
}

class _WeatherSearchBarState extends State<WeatherSearchBar> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.isNotEmpty;
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }

  void _clearText() {
    widget.controller.clear();
    setState(() {
      _hasText = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = ResponsiveLayout.isLandscape(context);
    final isMobile = ResponsiveLayout.isMobile(context);
    
    return Semantics(
      label: AppConstants.searchButtonSemanticLabel,
      textField: true,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isLandscape && !isMobile ? 600 : double.infinity,
        ),
        decoration: BoxDecoration(
          color: Color(AppConstants.cardBackgroundColor),
          borderRadius: BorderRadius.circular(AppConstants.searchBarBorderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: TextField(
          controller: widget.controller,
          style: TextStyle(
            color: Colors.white,
            fontSize: isLandscape && !isMobile ? 16 : 14,
          ),
          decoration: InputDecoration(
            hintText: AppConstants.searchHintText,
            hintStyle: TextStyle(
              color: Colors.white54,
              fontSize: isLandscape && !isMobile ? 16 : 14,
            ),
            prefixIcon: Icon(
              Icons.search,
              color: Colors.white54,
              size: isLandscape && !isMobile ? 24 : 20,
            ),
            suffixIcon: _hasText
                ? Semantics(
                    label: 'Clear search',
                    button: true,
                    child: IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: Colors.white54,
                        size: isLandscape && !isMobile ? 24 : 20,
                      ),
                      onPressed: _clearText,
                    ),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: isLandscape && !isMobile ? 24 : 20,
              vertical: isLandscape && !isMobile ? 18 : 15,
            ),
          ),
          onSubmitted: widget.onSearch,
        ),
      ),
    );
  }
}
