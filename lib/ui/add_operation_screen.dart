import 'package:fin_tracker/ccomponents/my_gradient.dart';
import 'package:fin_tracker/ccomponents/my_text.dart';
import 'package:fin_tracker/ccomponents/my_text_field.dart';
import 'package:fin_tracker/models/model_category.dart';
import 'package:fin_tracker/models/model_transaction.dart';
import 'package:fin_tracker/river_states/currency_provider.dart';
import 'package:fin_tracker/river_states/localsum_provider.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class AddOperationScreen extends StatefulWidget {
  const AddOperationScreen({super.key});

  @override
  State<AddOperationScreen> createState() => _AddOperationScreenState();
}

class _AddOperationScreenState extends State<AddOperationScreen> {
  final TextEditingController _sumController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  late List<Model_Category> redCategories;
  late List<Model_Category> greenCategories;
  String _selectedType = 'income';
  String _selectedCategory = '';

  @override
  void initState() {
    super.initState();
    redCategories = Model_Category.getRedCategories();
    greenCategories = Model_Category.getGreenCategories();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CurrencyProvider>().fetchCurrency();
    });
  }

  @override
  void dispose() {
    _sumController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> makeTransaction() async {
    final enteredAmount = double.tryParse(_sumController.text) ?? 0.0;
    final sumProvider = context.read<LocalSumProvider>();
    final currencyProvider = context.read<CurrencyProvider>();

    if (_selectedCategory.isEmpty) {
      _showSnackBar('Category is not selected');
      return;
    }
    if (enteredAmount <= 0) {
      _showSnackBar('Please enter a valid amount');
      return;
    }
    if (_selectedType == 'outcome' && !sumProvider.canAfford(enteredAmount)) {
      _showSnackBar('Not enough money, check your balance');
      return;
    }

    final currentBalance = sumProvider.realTotalBalance;
    final newBalance = _selectedType == 'income'
        ? currentBalance + enteredAmount
        : currentBalance - enteredAmount;

    final transaction = Model_Trancaction(
      id: const Uuid().v4(),
      type: _selectedType,
      amount: enteredAmount,
      category: _selectedCategory,
      date: DateTime.now(),
      comment: _commentController.text.trim(),
      dollarSum: currencyProvider.convertToUsd(enteredAmount),
      balanceAtPoint: newBalance,
    );

    await Hive.box<Model_Trancaction>('transactions').add(transaction);
    await Hive.box<Model_Trancaction>('history').add(transaction.copyWith());
    sumProvider.refresh();

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildTypeChip(String label, String type) {
    final isSelected = _selectedType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (!selected) return;
        setState(() {
          _selectedType = type;
          _selectedCategory = '';
          for (final item in [...redCategories, ...greenCategories]) {
            item.isSelected = false;
          }
        });
      },
    );
  }

  Widget _buildCategoryList(List<Model_Category> categories, Color themeColor) {
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final item = categories[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                for (final category in [...redCategories, ...greenCategories]) {
                  category.isSelected = false;
                }
                item.isSelected = true;
                _selectedCategory = item.name;
              });
            },
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.isSelected ? themeColor.withAlpha(50) : Colors.white,
                    border: Border.all(
                      color: themeColor,
                      width: item.isSelected ? 3 : 1,
                    ),
                  ),
                  child: item.icon,
                ),
                const SizedBox(height: 6),
                Text(item.name, style: const TextStyle(fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyProvider = context.watch<CurrencyProvider>();
    final sumProvider = context.watch<LocalSumProvider>();
    final kgs = double.tryParse(_sumController.text) ?? 0.0;
    final displayUsd = currencyProvider.convertToUsd(kgs);
    final categories = _selectedType == 'income' ? greenCategories : redCategories;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          currencyProvider.isLoading
              ? 'Fetching currency...'
              : 'USD: ${currencyProvider.dollarCourse.toStringAsFixed(2)} KGS',
          style: const TextStyle(fontSize: 14),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: myGradient),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: myGradient,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Available balance',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${sumProvider.realTotalBalance.toStringAsFixed(2)} KGS',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(40),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.savings_outlined,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: appSurfaceColor,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFFE9DCCA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Operation type',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildTypeChip('Доход', 'income'),
                      const SizedBox(width: 10),
                      _buildTypeChip('Расход', 'outcome'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Amount',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: appSurfaceMutedColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'KGS',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MyTextField(
                          hintText: '0.00',
                          controller: _sumController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: appSurfaceMutedColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'USD',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: currencyProvider.isLoading
                            ? const LinearProgressIndicator()
                            : MyText(
                                text: displayUsd.toStringAsFixed(2),
                                textColor: appAccentColor,
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Comment',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  MyTextField(
                    hintText: _selectedType == 'income'
                        ? 'Источник дохода'
                        : 'На что потратили?',
                    controller: _commentController,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: appSurfaceColor,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFFE9DCCA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Category',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCategoryList(
                    categories,
                    _selectedType == 'income'
                        ? appAccentColor
                        : const Color(0xFFC65D45),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: makeTransaction,
                child: const Text('Save operation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
