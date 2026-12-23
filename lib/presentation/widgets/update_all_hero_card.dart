import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import 'fapps_brand.dart';
import 'fapps_focusable.dart';

/// Card hero fiel ao Kit da Marca ("Atualizações Disponíveis" + contador + botão "Atualizar Tudo").
class UpdateAllHeroCard extends StatelessWidget {
  const UpdateAllHeroCard({
    super.key,
    required this.pendingCount,
    required this.totalApps,
    required this.isUpdatingAll,
    required this.onUpdateAll,
    this.compact = false,
    this.isTv = false,
    this.autofocus = false,
  });

  final int pendingCount;
  final int totalApps;
  final bool isUpdatingAll;
  final VoidCallback onUpdateAll;
  final bool compact;
  final bool isTv;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final hasUpdates = pendingCount > 0;
    final subtitle = hasUpdates
        ? '$pendingCount ${pendingCount == 1 ? 'aplicativo pronto' : 'aplicativos prontos'} para atualizar ou instalar.'
        : 'Todos os seus $totalApps aplicativos compatíveis estão prontos e verificados.';

    if (compact) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(FappsSpacing.lg),
        decoration: BoxDecoration(
          color: FappsColors.darkCharcoal,
          borderRadius: FappsRadii.brLg,
          border: Border.all(color: FappsColors.borderSubtle),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              FappsColors.sophisticatedRed.withValues(alpha: hasUpdates ? 0.16 : 0.06),
              FappsColors.darkCharcoal,
            ],
          ),
        ),
        child: Column(
          children: [
            Text(
              'ATUALIZAÇÕES DISPONÍVEIS',
              style: FappsTypography.mono(
                size: 10.5,
                weight: FontWeight.w600,
                color: FappsColors.textMuted,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasUpdates ? '$pendingCount ${pendingCount == 1 ? 'App' : 'Apps'}' : 'Em dia',
              style: FappsTypography.kpi(
                size: 46,
                color: FappsColors.pureWhite,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: FappsSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FappsFocusable(
                isTv: isTv,
                autofocus: autofocus,
                onPressed: (hasUpdates && !isUpdatingAll) ? onUpdateAll : null,
                borderRadius: FappsRadii.brSm,
                backgroundColor:
                    hasUpdates ? FappsColors.sophisticatedRed : FappsColors.surfaceSubtle,
                focusedBackgroundColor: FappsColors.sophisticatedRedHover,
                padding: const EdgeInsets.symmetric(vertical: 13),
                semanticLabel: 'Atualizar Tudo',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isUpdatingAll)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: FappsColors.pureWhite,
                        ),
                      )
                    else
                      Icon(
                        hasUpdates ? Icons.system_update_alt_rounded : Icons.check_rounded,
                        size: 18,
                        color: hasUpdates ? FappsColors.pureWhite : FappsColors.textMuted,
                      ),
                    const SizedBox(width: 8),
                    Text(
                      isUpdatingAll
                          ? 'Atualizando...'
                          : (hasUpdates ? 'Atualizar Tudo' : 'Tudo Atualizado'),
                      style: TextStyle(
                        fontFamily: FappsTypography.uiFamily,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: hasUpdates ? FappsColors.pureWhite : FappsColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: FappsColors.darkCharcoal,
        borderRadius: FappsRadii.brLg,
        border: Border.all(color: FappsColors.borderSubtle),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            FappsColors.sophisticatedRed.withValues(alpha: hasUpdates ? 0.2 : 0.08),
            FappsColors.darkCharcoal,
          ],
        ),
      ),
      child: Row(
        children: [
          const FappsMonogram(size: 52),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasUpdates
                      ? '$pendingCount ${pendingCount == 1 ? 'Atualização Disponível' : 'Atualizações Disponíveis'}'
                      : 'Todos os aplicativos atualizados',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: FappsColors.pureWhite,
                      ),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 16),
          FappsFocusable(
            isTv: isTv,
            autofocus: autofocus,
            onPressed: (hasUpdates && !isUpdatingAll) ? onUpdateAll : null,
            borderRadius: FappsRadii.brSm,
            backgroundColor:
                hasUpdates ? FappsColors.sophisticatedRed : FappsColors.surfaceSubtle,
            focusedBackgroundColor: FappsColors.sophisticatedRedHover,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
            semanticLabel: 'Atualizar Tudo',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isUpdatingAll)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: FappsColors.pureWhite,
                    ),
                  )
                else
                  Icon(
                    hasUpdates ? Icons.system_update_alt_rounded : Icons.check_circle_outline_rounded,
                    size: 18,
                    color: hasUpdates ? FappsColors.pureWhite : FappsColors.textMuted,
                  ),
                const SizedBox(width: 8),
                Text(
                  isUpdatingAll
                      ? 'Atualizando...'
                      : (hasUpdates ? 'Atualizar Tudo' : 'Em dia'),
                  style: TextStyle(
                    fontFamily: FappsTypography.uiFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: hasUpdates ? FappsColors.pureWhite : FappsColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
