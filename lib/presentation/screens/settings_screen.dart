import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../core/utils/formatters.dart';
import '../state/hub_controller.dart';
import '../widgets/fapps_brand.dart';
import '../widgets/fapps_focusable.dart';
import '../widgets/status_badge.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onSelfUpdate,
    this.isTv = false,
  });

  final HubController controller;
  final VoidCallback onSelfUpdate;
  final bool isTv;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.controller.manifestUrl);
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_urlController.text != widget.controller.manifestUrl &&
        !FocusScope.of(context).hasFocus) {
      _urlController.text = widget.controller.manifestUrl;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveAndSync() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.controller.updateManifestUrl(_urlController.text, switchToRemote: true);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final latestSelf = c.latestSelfVersion;

    return SingleChildScrollView(
      padding: EdgeInsets.all(widget.isTv ? FappsSpacing.xl : FappsSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Configurações',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gerencie a fonte do manifesto remoto, preferências de instalação e diagnósticos.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                StatusBadge.platform(c.manifestSource.label.toUpperCase()),
              ],
            ),
            const SizedBox(height: FappsSpacing.xl),

            // Manifesto Remoto
            _SettingsCard(
              title: 'Manifesto Remoto (manifest.json)',
              subtitle:
                  'Configure a URL hospedada no GitHub Releases, Cloudflare R2 ou servidor próprio.',
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _urlController,
                      style: FappsTypography.mono(
                        size: 13,
                        color: FappsColors.pureWhite,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'URL do manifest.json',
                        hintText: 'https://seu-dominio.com/manifest.json',
                        prefixIcon: Icon(
                          Icons.link_rounded,
                          color: FappsColors.textMuted,
                        ),
                      ),
                      keyboardType: TextInputType.url,
                      validator: (value) {
                        final raw = value?.trim() ?? '';
                        final uri = Uri.tryParse(raw);
                        if (raw.isEmpty ||
                            uri == null ||
                            (uri.scheme != 'https' && uri.scheme != 'http') ||
                            uri.host.isEmpty) {
                          return 'Informe uma URL válida começando com https:// ou http://';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Usar manifesto de demonstração embutido',
                        style: TextStyle(
                          fontFamily: FappsTypography.uiFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: FappsColors.pureWhite,
                        ),
                      ),
                      subtitle: Text(
                        'Ideal para testar o layout, o rollback e a auto-atualização sem servidor online.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      value: c.useDemoManifest,
                      onChanged: (v) => c.setUseDemoManifest(v),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        FappsFocusable(
                          isTv: widget.isTv,
                          onPressed: c.isSyncing ? null : _saveAndSync,
                          borderRadius: FappsRadii.brSm,
                          backgroundColor: FappsColors.sophisticatedRed,
                          focusedBackgroundColor: FappsColors.sophisticatedRedHover,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          semanticLabel: 'Salvar e Sincronizar',
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.save_rounded, size: 17, color: FappsColors.pureWhite),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Salvar e Sincronizar',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: FappsTypography.uiFamily,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: FappsColors.pureWhite,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        FappsFocusable(
                          isTv: widget.isTv,
                          onPressed: c.isSyncing ? null : () => c.syncNow(),
                          borderRadius: FappsRadii.brSm,
                          backgroundColor: FappsColors.surfaceElevated,
                          borderColor: FappsColors.borderStrong,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          semanticLabel: 'Sincronizar Agora',
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (c.isSyncing)
                                const SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: FappsColors.pureWhite,
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.sync_rounded,
                                  size: 17,
                                  color: FappsColors.pureWhite,
                                ),
                              const SizedBox(width: 8),
                              const Text(
                                'Sincronizar Agora',
                                style: TextStyle(
                                  fontFamily: FappsTypography.uiFamily,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: FappsColors.pureWhite,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (c.warningMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: FappsColors.statusWarningBg,
                          borderRadius: FappsRadii.brSm,
                          border: Border.all(
                            color: FappsColors.statusWarning.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          c.warningMessage!,
                          style: const TextStyle(
                            fontFamily: FappsTypography.uiFamily,
                            fontSize: 12.5,
                            color: FappsColors.statusWarning,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: FappsSpacing.md),

            // Preferências de Instalação e Cache
            _SettingsCard(
              title: 'Instalação e Cache',
              subtitle: 'Controle como pacotes são instalados e gerencie arquivos temporários.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Instalação silenciosa no Windows',
                      style: TextStyle(
                        fontFamily: FappsTypography.uiFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: FappsColors.pureWhite,
                      ),
                    ),
                    subtitle: Text(
                      'Usa os argumentos silentArgs do manifesto para .exe/.msi quando disponíveis.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    value: c.silentInstallWindows,
                    onChanged: (v) => c.setSilentInstallWindows(v),
                  ),
                  const Divider(height: 24),
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cache de instaladores baixados',
                            style: TextStyle(
                              fontFamily: FappsTypography.uiFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: FappsColors.pureWhite,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Espaço utilizado: ${formatBytes(c.cacheSizeBytes)}',
                            style: FappsTypography.mono(
                              size: 11.5,
                              color: FappsColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      FappsFocusable(
                        isTv: widget.isTv,
                        onPressed: () => c.clearDownloadCache(),
                        borderRadius: FappsRadii.brSm,
                        backgroundColor: FappsColors.surfaceElevated,
                        borderColor: FappsColors.borderStrong,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        semanticLabel: 'Limpar Cache',
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.cleaning_services_rounded,
                                size: 16, color: FappsColors.textSecondary),
                            SizedBox(width: 7),
                            Text(
                              'Limpar Cache',
                              style: TextStyle(
                                fontFamily: FappsTypography.uiFamily,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: FappsColors.pureWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: FappsSpacing.md),

            // Auto-atualização da Central
            _SettingsCard(
              title: 'Central FAPPS & Auto-atualização',
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const FappsAppIcon(size: 46),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'FAPPS v${c.selfVersion} (build ${c.selfVersionCode})',
                              style: FappsTypography.mono(
                                size: 13.5,
                                weight: FontWeight.w600,
                                color: FappsColors.pureWhite,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              c.selfUpdateAvailable && latestSelf != null
                                  ? 'Atualização v${latestSelf.version} disponível!'
                                  : 'Você está usando a versão mais recente.',
                              style: TextStyle(
                                fontFamily: FappsTypography.uiFamily,
                                fontSize: 12.5,
                                color: c.selfUpdateAvailable
                                    ? FappsColors.sophisticatedRedHover
                                    : FappsColors.statusUpToDate,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (c.selfUpdateAvailable)
                    FappsFocusable(
                      isTv: widget.isTv,
                      onPressed: widget.onSelfUpdate,
                      borderRadius: FappsRadii.brSm,
                      backgroundColor: FappsColors.sophisticatedRed,
                      focusedBackgroundColor: FappsColors.sophisticatedRedHover,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      semanticLabel: 'Atualizar Central FAPPS',
                      child: const Text(
                        'Atualizar Agora',
                        style: TextStyle(
                          fontFamily: FappsTypography.uiFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: FappsColors.pureWhite,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: FappsSpacing.md),

            // Diagnósticos do Dispositivo
            _SettingsCard(
              title: 'Diagnósticos do Dispositivo',
              child: Column(
                children: [
                  _DiagRow(label: 'Plataforma detectada', value: c.platform.displayLabel),
                  _DiagRow(label: 'Chave no manifesto', value: c.platform.manifestPlatformKey),
                  _DiagRow(label: 'Dispositivo', value: c.device.deviceName),
                  _DiagRow(label: 'Sistema operacional', value: c.device.osVersion),
                  if (c.device.supportedAbis.isNotEmpty)
                    _DiagRow(label: 'ABIs suportadas', value: c.device.supportedAbis.join(', ')),
                  _DiagRow(label: 'Última sincronização', value: formatDateTimePtBr(c.lastSync)),
                  _DiagRow(label: 'Apps compatíveis', value: '${c.filteredApps.length}'),
                ],
              ),
            ),
            const SizedBox(height: FappsSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: FappsColors.darkCharcoal,
        shape: RoundedRectangleBorder(
          borderRadius: FappsRadii.brMd,
          side: const BorderSide(color: FappsColors.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(FappsSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: FappsColors.pureWhite,
                    ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _DiagRow extends StatelessWidget {
  const _DiagRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 175,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: FappsTypography.mono(size: 12, color: FappsColors.pureWhite),
            ),
          ),
        ],
      ),
    );
  }
}
