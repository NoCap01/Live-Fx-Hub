import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/forex_provider.dart';
import '../widgets/connection_status_bar.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/sort_controls.dart';
import '../widgets/category_list_view.dart';
import '../widgets/simple_list_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Fx Hub'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All Instruments'),
            Tab(text: 'By Category'),
          ],
        ),
      ),
      body: Consumer<ForexProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${provider.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: provider.refresh,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              const ConnectionStatusBar(),
              const SearchBarWidget(),
              const SortControls(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [SimpleListView(), CategoryListView()],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
