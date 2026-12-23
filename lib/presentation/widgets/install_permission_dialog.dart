import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';

Future<bool?> showInstallPermissionDialog({required BuildContext context}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: FappsColors.sophisticatedRed.withValues(alpha: 0.16),
              borderRadius: FappsRadii.brSm,
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: FappsColors.sophisticatedRed,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Permissão necessária'),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: const Text(
          'Para instalar e atualizar aplicativos diretamente pela Central FAPPS, ative a permissão "Instalar apps desconhecidos" nas configurações do Android. Assim que você voltar, a instalação continuará automaticamente.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Agora não'),
        ),
        ElevatedButton.icon(
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.settings_rounded, size: 18),
          label: const Text('Abrir Configurações'),
        ),
      ],
    ),
  );
}
