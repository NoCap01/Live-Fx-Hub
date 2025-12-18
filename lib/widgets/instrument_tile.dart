import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/instrument.dart';

class InstrumentTile extends StatefulWidget {
  final Instrument instrument;
  final bool showCategory;

  const InstrumentTile({
    super.key,
    required this.instrument,
    this.showCategory = false,
  });

  @override
  State<InstrumentTile> createState() => _InstrumentTileState();
}

class _InstrumentTileState extends State<InstrumentTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Color?> _colorAnimation;

  // Cached values to avoid repeated calculations
  String? _cachedBidPrice;
  String? _cachedAskPrice;
  String? _cachedChangePercent;
  DateTime? _lastCacheUpdate;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100), // Faster animation
      vsync: this,
    );
    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.blue.withValues(alpha: 0.2), // Subtle flash
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    _updateCache();
  }

  @override
  void didUpdateWidget(InstrumentTile oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only trigger animation and cache update if prices actually changed
    if (oldWidget.instrument.lastUpdate != widget.instrument.lastUpdate &&
        widget.instrument.lastUpdate != null) {
      _updateCache();
      _triggerFlashAnimation();
    }
  }

  void _updateCache() {
    final instrument = widget.instrument;
    _cachedBidPrice =
        instrument.bidPrice != null ? _formatPrice(instrument.bidPrice!) : '--';
    _cachedAskPrice =
        instrument.askPrice != null ? _formatPrice(instrument.askPrice!) : '--';
    _cachedChangePercent =
        '${instrument.changePercent >= 0 ? '+' : ''}${instrument.changePercent.toStringAsFixed(2)}%';
    _lastCacheUpdate = instrument.lastUpdate;
  }

  void _triggerFlashAnimation() {
    // Throttle animations for ultra-high frequency updates
    if (!_animationController.isAnimating) {
      _animationController.forward().then((_) {
        if (mounted) {
          _animationController.reverse();
        }
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final instrument = widget.instrument;
    final hasPrice = instrument.bidPrice != null && instrument.askPrice != null;

    // Use cached values if available and current
    final bidText =
        (_lastCacheUpdate == instrument.lastUpdate && _cachedBidPrice != null)
            ? _cachedBidPrice!
            : (hasPrice ? _formatPrice(instrument.bidPrice!) : '--');

    final askText =
        (_lastCacheUpdate == instrument.lastUpdate && _cachedAskPrice != null)
            ? _cachedAskPrice!
            : (hasPrice ? _formatPrice(instrument.askPrice!) : '--');

    final changeText = (_lastCacheUpdate == instrument.lastUpdate &&
            _cachedChangePercent != null)
        ? _cachedChangePercent!
        : '${instrument.changePercent >= 0 ? '+' : ''}${instrument.changePercent.toStringAsFixed(2)}%';

    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          decoration: BoxDecoration(
            color: _colorAnimation.value ?? const Color(0xFF2D2D2D),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[700]!),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Symbol and Name (static content - no need to rebuild)
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        instrument.symbol,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.showCategory) ...[
                        const SizedBox(height: 2),
                        Text(
                          instrument.categoryName,
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 11,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        instrument.name,
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Bid Price (SELL) - optimized with cached values
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'SELL',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        bidText,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Ask Price (BUY) - optimized with cached values
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'BUY',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        askText,
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // % Change - optimized with cached values
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'CHANGE',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        changeText,
                        style: TextStyle(
                          color: instrument.changePercent >= 0
                              ? Colors.green
                              : Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000) {
      return NumberFormat('#,##0.00').format(price);
    } else if (price >= 1) {
      return price.toStringAsFixed(5);
    } else {
      return price.toStringAsFixed(6);
    }
  }
}
