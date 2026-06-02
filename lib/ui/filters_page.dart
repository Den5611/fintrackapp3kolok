import 'package:fin_tracker/ccomponents/item_transaction.dart';
import 'package:fin_tracker/ccomponents/my_gradient.dart';
import 'package:fin_tracker/models/model_category.dart';
import 'package:fin_tracker/models/model_transaction.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';

class FiltersPage extends StatefulWidget {
  const FiltersPage({super.key});

  @override
  State<FiltersPage> createState() => _FiltersPageState();
}

class _FiltersPageState extends State<FiltersPage> {
  String _activeType = 'all';
  String _selectedCategory = 'all';
  DateTime? _selectedDate;
  bool _sortNewestFirst = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _activeType = 'all';
      _selectedCategory = 'all';
      _selectedDate = null;
      _sortNewestFirst = true;
      _searchController.clear();
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 1),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final historyBox = Hive.box<Model_Trancaction>('history');
    final allTransactions = historyBox.values.toList();
    final baseCategories = [
      ...Model_Category.getGreenCategories().map((item) => item.name),
      ...Model_Category.getRedCategories().map((item) => item.name),
    ];
    final dataCategories = allTransactions.map((item) => item.category);
    final categories = <String>{...baseCategories, ...dataCategories}.toList()
      ..sort();

    List<Model_Trancaction> displayList = List<Model_Trancaction>.from(
      allTransactions,
    );

    if (_activeType != 'all') {
      displayList = displayList
          .where((item) => item.type == _activeType)
          .toList();
    }

    if (_selectedCategory != 'all') {
      displayList = displayList
          .where((item) => item.category == _selectedCategory)
          .toList();
    }

    if (_selectedDate != null) {
      displayList = displayList.where((item) {
        final date = _selectedDate!;
        return item.date.day == date.day &&
            item.date.month == date.month &&
            item.date.year == date.year;
      }).toList();
    }

    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      displayList = displayList.where((item) {
        return item.comment.toLowerCase().contains(query.toLowerCase()) ||
            item.category.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }

    displayList.sort((a, b) {
      return _sortNewestFirst
          ? b.date.compareTo(a.date)
          : a.date.compareTo(b.date);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Фильтр операций'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'Settings',
          ),
        ],
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: myGradient),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: appSurfaceColor,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFFE9DCCA)),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Поиск по комментарию или категории',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            _selectedDate == null
                                ? 'Выбрать дату'
                                : _formatDate(_selectedDate!),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Сбросить фильтры',
                        onPressed: _resetFilters,
                        icon: const Icon(Icons.restart_alt_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Type',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildTypeChip('Все', 'all'),
                        _buildTypeChip('Доход', 'income'),
                        _buildTypeChip('Расход', 'outcome'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Category',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCategoryChip('Все категории', 'all'),
                        ...categories.map(
                          (category) => _buildCategoryChip(category, category),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: [
                Text(
                  'Найдено: ${displayList.length}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Новые'),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('Старые'),
                    ),
                  ],
                  selected: {_sortNewestFirst},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _sortNewestFirst = selection.first;
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: displayList.isEmpty
                ? Center(
                    child: Container(
                      margin: const EdgeInsets.all(24),
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: appSurfaceColor,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFE9DCCA)),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.filter_alt_off_rounded, size: 46),
                          Text(
                            'Ничего не найдено',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          Text(
                            'Попробуй изменить фильтры или сбросить их.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: displayList.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ItemTransaction(transaction: displayList[index]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _activeType == value,
        onSelected: (selected) {
          if (selected) {
            setState(() => _activeType = value);
          }
        },
      ),
    );
  }

  Widget _buildCategoryChip(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: _selectedCategory == value,
        onSelected: (selected) {
          if (selected) {
            setState(() => _selectedCategory = value);
          }
        },
      ),
    );
  }
}
