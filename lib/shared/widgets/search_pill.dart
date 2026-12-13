import 'package:flutter/material.dart';
import 'package:memosyne/core/theme/app_theme.dart';

/// Looks like a search field, but tapping it opens another page.
class SearchPill extends StatelessWidget {
  const SearchPill({super.key, required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  hint,
                  style: const TextStyle(color: AppColors.maroonSoft),
                ),
              ),
              const Icon(Icons.search, color: AppColors.maroon),
            ],
          ),
        ),
      ),
    );
  }
}
