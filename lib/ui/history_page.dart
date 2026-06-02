import 'package:fin_tracker/ccomponents/item_transaction.dart';
import 'package:fin_tracker/ccomponents/my_gradient.dart';
import 'package:fin_tracker/models/model_transaction.dart';
import 'package:fin_tracker/river_states/localsum_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final historyBox = Hive.box<Model_Trancaction>('history');
    final screenHeight = MediaQuery.of(context).size.height;
    final compactHeader = screenHeight < 780;

    return ValueListenableBuilder(
      valueListenable: historyBox.listenable(),
      builder: (context, Box<Model_Trancaction> box, _) {
        final transactions = box.values.toList().reversed.toList();
        final realBalance = context.watch<LocalSumProvider>().realTotalBalance;

        return Scaffold(
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: compactHeader ? 185 : 210,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(gradient: myGradient),
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          compactHeader ? 14 : 20,
                          20,
                          compactHeader ? 12 : 18,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'History',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: compactHeader ? 28 : 34,
                                        ),
                                  ),
                                ),
                                IconButton.filled(
                                  onPressed: () => context.push('/settings'),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white.withAlpha(44),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.settings_rounded),
                                  tooltip: 'Settings',
                                ),
                              ],
                            ),
                            SizedBox(height: compactHeader ? 4 : 8),
                            Text(
                              'A timeline of every saved movement in your wallet.',
                              maxLines: compactHeader ? 1 : 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: compactHeader ? 14 : 16,
                              ),
                            ),
                            SizedBox(height: compactHeader ? 14 : 24),
                            Text(
                              '${transactions.length} records',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: appSurfaceColor,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: const Color(0xFFE9DCCA)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Wallet snapshot',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${realBalance.toStringAsFixed(2)} KGS',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: appTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: appAccentSoftColor,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.schedule_rounded,
                            color: appAccentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (transactions.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: Text('No transactions yet')),
                )
              else
                SliverList.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final tx = transactions[index];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Column(
                        children: [
                          ItemTransaction(transaction: tx),
                          Padding(
                            padding: const EdgeInsets.only(
                              right: 8,
                              top: 8,
                              bottom: 10,
                            ),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'Wallet: ${tx.balanceAtPoint?.toStringAsFixed(2) ?? '0.00'} KGS',
                                style: const TextStyle(
                                  color: appAccentColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        );
      },
    );
  }
}
