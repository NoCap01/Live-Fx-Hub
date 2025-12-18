import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/forex_provider.dart';
import 'instrument_tile.dart';

class CategoryListView extends StatefulWidget {
  const CategoryListView({super.key});

  @override
  State<CategoryListView> createState() => _CategoryListViewState();
}

class _CategoryListViewState extends State<CategoryListView> {
  final Set<int> _expandedCategories = {1, 2, 3, 4}; // All expanded by default

  @override
  Widget build(BuildContext context) {
    return Consumer<ForexProvider>(
      builder: (context, provider, child) {
        final instrumentsByCategory = provider.instrumentsByCategory;

        if (instrumentsByCategory.isEmpty) {
          return const Center(
            child: Text(
              'No instruments found',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView(
          children: [
            _buildCategorySection(
              1,
              'Currencies',
              instrumentsByCategory[1] ?? [],
            ),
            _buildCategorySection(
              2,
              'Commodities',
              instrumentsByCategory[2] ?? [],
            ),
            _buildCategorySection(3, 'Indices', instrumentsByCategory[3] ?? []),
            _buildCategorySection(4, 'Crypto', instrumentsByCategory[4] ?? []),
          ],
        );
      },
    );
  }

  Widget _buildCategorySection(int type, String title, List instruments) {
    if (instruments.isEmpty) return const SizedBox.shrink();

    final isExpanded = _expandedCategories.contains(type);

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF3D3D3D),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[600]!),
          ),
          child: InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedCategories.remove(type);
                } else {
                  _expandedCategories.add(type);
                }
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    _getCategoryIcon(type),
                    color: _getCategoryColor(type),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(type).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${instruments.length}',
                      style: TextStyle(
                        color: _getCategoryColor(type),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: isExpanded ? null : 0,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isExpanded ? 1.0 : 0.0,
            child: isExpanded
                ? Column(
                    children: instruments
                        .map<Widget>(
                          (instrument) => InstrumentTile(
                            key: ValueKey(instrument.symbol),
                            instrument: instrument,
                          ),
                        )
                        .toList(),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  IconData _getCategoryIcon(int type) {
    switch (type) {
      case 1:
        return Icons.currency_exchange;
      case 2:
        return Icons.trending_up;
      case 3:
        return Icons.show_chart;
      case 4:
        return Icons.currency_bitcoin;
      default:
        return Icons.category;
    }
  }

  Color _getCategoryColor(int type) {
    switch (type) {
      case 1:
        return Colors.blue;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.purple;
      case 4:
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}
