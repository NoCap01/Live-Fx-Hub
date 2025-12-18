import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/forex_provider.dart';
import 'instrument_tile.dart';

class SimpleListView extends StatelessWidget {
  const SimpleListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ForexProvider>(
      builder: (context, provider, child) {
        final instruments = provider.instruments;

        if (instruments.isEmpty) {
          return const Center(
            child: Text(
              'No instruments found',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: instruments.length,
          itemBuilder: (context, index) {
            final instrument = instruments[index];
            return InstrumentTile(
              key: ValueKey(instrument.symbol),
              instrument: instrument,
              showCategory: true,
            );
          },
        );
      },
    );
  }
}
