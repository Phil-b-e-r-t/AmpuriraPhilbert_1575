import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../backup.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Settings > Export data. Copies a backup to the clipboard, so it works offline on every platform.
class ExportDataForm extends StatelessWidget {
  const ExportDataForm({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    Future<void> copy(String label, String text) async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) context.snack('$label copied. Paste it into a notes app, email or spreadsheet.');
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text(
          'Your data is stored on this device only. Copy it here and paste it somewhere safe to keep a backup. This works without internet.',
          style: TextStyle(fontSize: 12.5, color: C.grey, height: 1.45)),
      const SizedBox(height: 20),
      PrimaryButton('Copy full backup (JSON)', icon: Icons.copy_all_outlined, onTap: () => copy('Backup', s.backupJson())),
      const SizedBox(height: 12),
      PrimaryButton('Copy sales (CSV)', outlined: true, icon: Icons.receipt_long_outlined, onTap: () => copy('Sales', s.salesCsv())),
      const SizedBox(height: 12),
      PrimaryButton('Copy inventory (CSV)', outlined: true, icon: Icons.inventory_2_outlined, onTap: () => copy('Inventory', s.inventoryCsv())),
    ]);
  }
}
