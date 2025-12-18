import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/forex_provider.dart';

class SortControls extends StatelessWidget {
  const SortControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ForexProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Text(
                'Sort by:',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 12),
              _buildSortButton(
                context,
                'Symbol',
                'symbol',
                provider.sortBy == 'symbol',
                provider.sortAscending,
              ),
              const SizedBox(width: 8),
              _buildSortButton(
                context,
                '% Change',
                'change',
                provider.sortBy == 'change',
                provider.sortAscending,
              ),
              const SizedBox(width: 8),
              _buildSortButton(
                context,
                'Bid',
                'bid',
                provider.sortBy == 'bid',
                provider.sortAscending,
              ),
              const SizedBox(width: 8),
              _buildSortButton(
                context,
                'Ask',
                'ask',
                provider.sortBy == 'ask',
                provider.sortAscending,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortButton(
    BuildContext context,
    String label,
    String sortKey,
    bool isActive,
    bool isAscending,
  ) {
    return GestureDetector(
      onTap: () {
        context.read<ForexProvider>().updateSort(sortKey);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.blue[600] : const Color(0xFF2D2D2D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? Colors.blue[400]! : Colors.grey[600]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[300],
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            if (isActive) ...[
              const SizedBox(width: 4),
              Icon(
                isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                size: 12,
                color: Colors.white,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
