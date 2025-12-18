import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import '../models/instrument.dart';
import '../services/api_service.dart';
import '../services/websocket_service.dart';

class ForexProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final WebSocketService _webSocketService = WebSocketService();

  // Core data structures optimized for high-frequency updates
  List<Instrument> _instruments = [];
  Map<String, Instrument> _instrumentMap = {};
  Map<String, int> _instrumentIndexMap = {}; // For O(1) lookups

  // UI state
  String _searchQuery = '';
  String _sortBy = 'symbol';
  bool _sortAscending = true;
  bool _isLoading = true;
  String? _error;

  // Cached filtered/sorted lists to avoid recomputation
  List<Instrument> _cachedFilteredInstruments = [];
  Map<int, List<Instrument>> _cachedCategorizedInstruments = {};
  bool _cacheValid = false;

  StreamSubscription? _priceSubscription;
  StreamSubscription? _statusSubscription;

  // High-frequency update optimization
  final Set<String> _updatedSymbols = <String>{};
  Timer? _batchUpdateTimer;
  int _updateCount = 0;
  bool _isUpdating = false;

  // Getters with caching
  List<Instrument> get instruments {
    if (!_cacheValid) {
      _rebuildCache();
    }
    return _cachedFilteredInstruments;
  }

  Map<int, List<Instrument>> get instrumentsByCategory {
    if (!_cacheValid) {
      _rebuildCache();
    }
    return _cachedCategorizedInstruments;
  }

  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ConnectionStatus get connectionStatus => _webSocketService.status;

  ForexProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Load instruments from API
      await _loadInstruments();

      // Start WebSocket connection
      await _connectWebSocket();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadInstruments() async {
    try {
      _instruments = await _apiService.fetchInstruments();

      // Build optimized lookup maps
      _instrumentMap.clear();
      _instrumentIndexMap.clear();

      for (int i = 0; i < _instruments.length; i++) {
        final instrument = _instruments[i];
        _instrumentMap[instrument.symbol] = instrument;
        _instrumentIndexMap[instrument.symbol] = i;
      }

      _invalidateCache();
      _error = null;

      debugPrint(
          '✅ Loaded ${_instruments.length} instruments with optimized lookups');
    } catch (e) {
      _error = 'Failed to load instruments: $e';
      rethrow;
    }
  }

  Future<void> _connectWebSocket() async {
    try {
      // Listen to connection status changes
      _statusSubscription = _webSocketService.statusStream.listen((status) {
        notifyListeners();
      });

      // Listen to price updates
      _priceSubscription = _webSocketService.priceStream.listen((data) {
        _handlePriceUpdate(data);
      });

      // Connect to WebSocket
      await _webSocketService.connect();
    } catch (e) {
      print('WebSocket connection error: $e');
    }
  }

  // Ultra-high frequency price update handler (500+ updates/sec)
  void _handlePriceUpdate(Map<String, dynamic> data) {
    try {
      final symbol = data['symbol'] as String?;
      final bid = (data['bid'] as num?)?.toDouble();
      final ask = (data['ask'] as num?)?.toDouble();

      if (symbol != null && (bid != null || ask != null)) {
        final instrument = _instrumentMap[symbol];
        if (instrument != null) {
          // Direct price update without triggering UI rebuild
          instrument.updatePrice(
              bid ?? instrument.bidPrice ?? 0, ask ?? instrument.askPrice ?? 0);

          // Track updated symbols for batch processing
          _updatedSymbols.add(symbol);
          _updateCount++;

          // Use frame-based batching for 60fps performance
          if (!_isUpdating) {
            _isUpdating = true;
            SchedulerBinding.instance.addPostFrameCallback((_) {
              _processBatchUpdate();
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error handling price update: $e');
    }
  }

  void _processBatchUpdate() {
    if (_updatedSymbols.isEmpty) {
      _isUpdating = false;
      return;
    }

    // Clear the batch
    _updatedSymbols.clear();
    _isUpdating = false;

    // Single UI update for all price changes in this frame
    notifyListeners();

    // Performance logging (remove in production)
    if (_updateCount % 100 == 0) {
      debugPrint('🚀 Processed ${_updateCount} price updates');
    }
  }

  // Optimized cache rebuilding - only called when filters/sort change
  void _rebuildCache() {
    // Filter instruments
    if (_searchQuery.isEmpty) {
      _cachedFilteredInstruments = List.from(_instruments);
    } else {
      final query = _searchQuery.toLowerCase();
      _cachedFilteredInstruments = _instruments.where((instrument) {
        return instrument.symbol.toLowerCase().contains(query) ||
            instrument.name.toLowerCase().contains(query);
      }).toList();
    }

    // Sort instruments using optimized comparisons
    _cachedFilteredInstruments.sort((a, b) {
      int comparison;
      switch (_sortBy) {
        case 'symbol':
          comparison = a.symbol.compareTo(b.symbol);
          break;
        case 'change':
          comparison = a.changePercent.compareTo(b.changePercent);
          break;
        case 'bid':
          comparison = (a.bidPrice ?? 0).compareTo(b.bidPrice ?? 0);
          break;
        case 'ask':
          comparison = (a.askPrice ?? 0).compareTo(b.askPrice ?? 0);
          break;
        default:
          comparison = a.symbol.compareTo(b.symbol);
      }
      return _sortAscending ? comparison : -comparison;
    });

    // Build categorized view
    _cachedCategorizedInstruments.clear();
    for (final instrument in _cachedFilteredInstruments) {
      _cachedCategorizedInstruments
          .putIfAbsent(instrument.type, () => [])
          .add(instrument);
    }

    // Sort within each category
    for (final category in _cachedCategorizedInstruments.values) {
      category.sort((a, b) => a.symbol.compareTo(b.symbol));
    }

    _cacheValid = true;
  }

  void _invalidateCache() {
    _cacheValid = false;
  }

  void updateSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      _invalidateCache();
      notifyListeners();
    }
  }

  void updateSort(String sortBy, {bool? ascending}) {
    bool changed = false;

    if (_sortBy != sortBy) {
      _sortBy = sortBy;
      changed = true;
    }

    if (ascending != null) {
      if (_sortAscending != ascending) {
        _sortAscending = ascending;
        changed = true;
      }
    } else {
      // Toggle if same sort field
      if (_sortBy == sortBy) {
        _sortAscending = !_sortAscending;
        changed = true;
      } else {
        _sortAscending = true;
        changed = true;
      }
    }

    if (changed) {
      _invalidateCache();
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _loadInstruments();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void reconnectWebSocket() {
    _webSocketService.connect();
  }

  @override
  void dispose() {
    _batchUpdateTimer?.cancel();
    _priceSubscription?.cancel();
    _statusSubscription?.cancel();
    _webSocketService.dispose();
    _updatedSymbols.clear();
    super.dispose();
  }
}
