import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../domain/models/manifest_models.dart';

enum DowngradeDialogResult {
  cancel,
  uninstallAndInstall,
  tryDirectInstall,
}

Future<DowngradeDialogResult?> showDowngradeDialog({
  required BuildContext context,
  required ManagedApp app,
  required String currentVersion,
  required AppVersion targetVersion,
}) {
  return showDialog<DowngradeDialogResult>(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: FappsColors.statusWarningBg,
              borderRadius: FappsRadii.brSm,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: FappsColors.statusWarning,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Downgrade no Android'),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Você está voltando ${app.name} da versão v$currentVersion para v${targetVersion.version}.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: FappsColors.pureWhite,
                  ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: FappsColors.surfaceSidebar,
                borderRadius: FappsRadii.brSm,
                border: Border.all(color: FappsColors.borderSubtle),
              ),
              child: const Text(
                'Por segurança, o Android geralmente bloqueia a instalação de um APK com versionCode inferior sobre a versão atual. Recomendamos desinstalar a versão atual primeiro e depois instalar a versão anterior.',
                style: TextStyle(
                  fontFamily: FappsTypography.uiFamily,
                  fontSize: 13,
                  height: 1.45,
                  color: FappsColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(DowngradeDialogResult.cancel),
          child: const Text('Cancelar'),
        ),
        OutlinedButton(
          onPressed: () =>
              Navigator.of(context).pop(DowngradeDialogResult.tryDirectInstall),
          child: const Text('Tentar Mesmo Assim'),
        ),
        ElevatedButton.icon(
          onPressed: () =>
              Navigator.of(context).pop(DowngradeDialogResult.uninstallAndInstall),
          icon: const Icon(Icons.delete_outline_rounded, size: 18),
          label: const Text('Desinstalar Primeiro'),
        ),
      ],
    ),
  );
}
