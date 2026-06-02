import 'package:fin_tracker/models/model_transaction.dart';
import 'package:hive/hive.dart';
import 'package:flutter/foundation.dart';

class LocalSumProvider with ChangeNotifier {
  double get realTotalBalance {
    try {
      final historyBox = Hive.box<Model_Trancaction>('history');
      var total = 0.0;
      for (final item in historyBox.values) {
        if (item.type == 'income') {
          total += item.amount;
        } else {
          total -= item.amount;
        }
      }
      return total;
    } catch (_) {
      return 0.0;
    }
  }

  List<Model_Trancaction> sortCategoryListTransactions(String categoryName) {
    final box = Hive.box<Model_Trancaction>('history');
    return box.values.where((item) => item.category == categoryName).toList();
  }

  List<Model_Trancaction> sortDateListTransactions(DateTime date) {
    final box = Hive.box<Model_Trancaction>('history');
    return box.values.where((item) {
      return item.date.day == date.day &&
          item.date.month == date.month &&
          item.date.year == date.year;
    }).toList();
  }

  List<Model_Trancaction> sortTypeTransactions(String type) {
    final box = Hive.box<Model_Trancaction>('history');
    return box.values.where((item) => item.type == type).toList();
  }

  List<Model_Trancaction> querySearchListCommentTransactions(String query) {
    final box = Hive.box<Model_Trancaction>('history');
    if (query.isEmpty) return box.values.toList();

    return box.values.where((item) {
      return item.comment.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  bool canAfford(double amount) => realTotalBalance >= amount;

  void refresh() {
    notifyListeners();
  }
}
