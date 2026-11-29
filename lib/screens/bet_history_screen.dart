import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class BetHistoryScreen extends StatefulWidget {
  const BetHistoryScreen({super.key});

  @override
  State<BetHistoryScreen> createState() => _BetHistoryScreenState();
}

class _BetHistoryScreenState extends State<BetHistoryScreen> {
  List<BetRecord> _bets = [];
  double _turnover = 0.0;
  double _netPnl = 0.0;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBets();
  }

  Future<void> _loadBets() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await ApiClient.getBetHistory();
      setState(() {
        _bets = res['bets'] as List<BetRecord>;
        _turnover = (res['turnover'] as num?)?.toDouble() ?? 0.0;
        _netPnl = (res['net_pnl'] as num?)?.toDouble() ?? 0.0;
      });
    } catch (e) {
      setState(() => _error = e.toString().replaceAll("Exception: ", ""));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Users Betting History"),
        backgroundColor: AppTheme.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.gold),
            onPressed: _loadBets,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(_error!, style: const TextStyle(color: AppTheme.danger)),
                  ),
                )
              : Column(
                  children: [
                    // Summary Cards
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF4A1572)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Total Turnover", style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                                  const SizedBox(height: 4),
                                  Text(
                                    "₹${_turnover.toStringAsFixed(2)}",
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF4A1572)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Net P&L", style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                                  const SizedBox(height: 4),
                                  Text(
                                    "₹${_netPnl.toStringAsFixed(2)}",
                                    style: TextStyle(
                                      color: _netPnl >= 0 ? AppTheme.success : AppTheme.danger,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _bets.isEmpty
                          ? const Center(
                              child: Text("No betting records found", style: TextStyle(color: AppTheme.textMuted)),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              itemCount: _bets.length,
                              itemBuilder: (context, index) {
                                final bet = _bets[index];
                                final isWin = bet.netPnl >= 0;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surface,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFF38155A)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              bet.title,
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              "${bet.category.toUpperCase()} • ${bet.createdAt}",
                                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            "Bet: ₹${bet.amount.toStringAsFixed(2)}",
                                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "${isWin ? '+' : ''}₹${bet.netPnl.toStringAsFixed(2)}",
                                            style: TextStyle(
                                              color: isWin ? AppTheme.success : AppTheme.danger,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
