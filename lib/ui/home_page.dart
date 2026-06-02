import 'package:fin_tracker/ccomponents/delete_alert_dialog.dart';
import 'package:fin_tracker/ccomponents/item_transaction.dart';
import 'package:fin_tracker/ccomponents/my_gradient.dart';
import 'package:fin_tracker/models/model_transaction.dart';
import 'package:fin_tracker/river_states/currency_provider.dart';
import 'package:fin_tracker/river_states/localsum_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box<Model_Trancaction> transactionBox =
      Hive.box<Model_Trancaction>('transactions');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CurrencyProvider>().fetchCurrency();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sumProvider = context.watch<LocalSumProvider>();
    final realBalance = sumProvider.realTotalBalance;
    final screenHeight = MediaQuery.of(context).size.height;
    final compactHeader = screenHeight < 780;

    return ValueListenableBuilder(
      valueListenable: transactionBox.listenable(),
      builder: (context, Box<Model_Trancaction> box, _) {
        final transactions = box.values.toList().reversed.toList();

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/add_operation'),
            backgroundColor: appTextColor,
            foregroundColor: Colors.white,
            label: const Text('New operation'),
            icon: const Icon(Icons.add_rounded),
          ),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: compactHeader ? 240 : 270,
                floating: false,
                pinned: false,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(gradient: myGradient),
                    child: SafeArea(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final innerCompact = constraints.maxHeight < 250;
                          return Padding(
                            padding: EdgeInsets.fromLTRB(
                              20,
                              innerCompact ? 12 : 18,
                              20,
                              innerCompact ? 14 : 20,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'My Wallet',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              fontSize: innerCompact ? 28 : 34,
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
                                SizedBox(height: innerCompact ? 4 : 8),
                                Text(
                                  'Track spending with a cleaner daily overview.',
                                  maxLines: innerCompact ? 1 : 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: Colors.white70,
                                        fontSize: innerCompact ? 14 : 16,
                                      ),
                                ),
                                SizedBox(height: innerCompact ? 14 : 22),
                                Container(
                                  padding: EdgeInsets.all(innerCompact ? 14 : 18),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(44),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: Colors.white.withAlpha(60),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Current balance',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: innerCompact ? 12 : 13,
                                              ),
                                            ),
                                            SizedBox(height: innerCompact ? 4 : 6),
                                            Text(
                                              '${realBalance.toStringAsFixed(2)} KGS',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: innerCompact ? 24 : 28,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: innerCompact ? 10 : 14),
                                      Container(
                                        width: innerCompact ? 46 : 54,
                                        height: innerCompact ? 46 : 54,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withAlpha(38),
                                          borderRadius: BorderRadius.circular(18),
                                        ),
                                        child: const Icon(
                                          Icons.account_balance_wallet_rounded,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Recent transactions',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: appTextColor,
                                  ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: appSurfaceMutedColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${transactions.length} items',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: appTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (transactions.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.all(24),
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: appSurfaceColor,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFE9DCCA)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 46,
                            color: appAccentColor,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No transactions yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Add your first operation to start tracking money.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverList.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final tx = transactions[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 7,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onLongPress: () {
                          deleteAcceptDialog(
                            context: context,
                            modelTransaction: tx,
                          );
                        },
                        child: ItemTransaction(transaction: tx),
                      ),
                    );
                  },
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      },
    );
  }
}
