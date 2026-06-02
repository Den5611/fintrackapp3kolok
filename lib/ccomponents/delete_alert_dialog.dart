import 'package:fin_tracker/models/model_transaction.dart';
import 'package:fin_tracker/river_states/localsum_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> deleteAcceptDialog({
  required BuildContext context,
  required Model_Trancaction modelTransaction,
}) async {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await modelTransaction.delete();
              if (context.mounted) {
                context.read<LocalSumProvider>().refresh();
              }
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
}
