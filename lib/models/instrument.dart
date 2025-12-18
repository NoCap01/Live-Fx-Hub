class Instrument {
  final int id;
  final String symbol;
  final String name;
  final int type;
  final double swapBuy;
  final double swapSell;
  final double margin;
  final double spread;
  final int pips;
  final DateTime createdAt;

  // Live price data
  double? bidPrice;
  double? askPrice;
  double? firstReceivedPrice;
  double changePercent;
  DateTime? lastUpdate;

  Instrument({
    required this.id,
    required this.symbol,
    required this.name,
    required this.type,
    required this.swapBuy,
    required this.swapSell,
    required this.margin,
    required this.spread,
    required this.pips,
    required this.createdAt,
    this.bidPrice,
    this.askPrice,
    this.firstReceivedPrice,
    this.changePercent = 0.0,
    this.lastUpdate,
  });

  factory Instrument.fromJson(Map<String, dynamic> json) {
    return Instrument(
      id: json['id'],
      symbol: json['symbol'],
      name: json['name'],
      type: json['type'],
      swapBuy: (json['swap_buy'] as num).toDouble(),
      swapSell: (json['swap_sell'] as num).toDouble(),
      margin: (json['margin'] as num).toDouble(),
      spread: (json['spread'] as num).toDouble(),
      pips: json['pips'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  String get categoryName {
    switch (type) {
      case 1:
        return 'Currencies';
      case 2:
        return 'Commodities';
      case 3:
        return 'Indices';
      case 4:
        return 'Crypto';
      default:
        return 'Other';
    }
  }

  void updatePrice(double bid, double ask) {
    bidPrice = bid;
    askPrice = ask;
    lastUpdate = DateTime.now();

    // Set first received price if not set
    firstReceivedPrice ??= (bid + ask) / 2;

    // Calculate percentage change
    if (firstReceivedPrice != null && firstReceivedPrice! > 0) {
      final currentPrice = (bid + ask) / 2;
      changePercent =
          ((currentPrice - firstReceivedPrice!) / firstReceivedPrice!) * 100;
    }
  }

  Instrument copyWith({
    double? bidPrice,
    double? askPrice,
    double? firstReceivedPrice,
    double? changePercent,
    DateTime? lastUpdate,
  }) {
    return Instrument(
      id: id,
      symbol: symbol,
      name: name,
      type: type,
      swapBuy: swapBuy,
      swapSell: swapSell,
      margin: margin,
      spread: spread,
      pips: pips,
      createdAt: createdAt,
      bidPrice: bidPrice ?? this.bidPrice,
      askPrice: askPrice ?? this.askPrice,
      firstReceivedPrice: firstReceivedPrice ?? this.firstReceivedPrice,
      changePercent: changePercent ?? this.changePercent,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }
}
