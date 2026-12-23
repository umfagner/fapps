import 'package:fapps/domain/models/installed_app_info.dart';
import 'package:fapps/domain/models/manifest_models.dart';
import 'package:fapps/domain/services/version_comparator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('compareVersions', () {
    test('prefers versionCode when both are positive and differ', () {
      expect(compareVersions('1.9.0', 200, '2.0.0', 190), greaterThan(0));
      expect(compareVersions('2.0.0', 100, '1.0.0', 110), lessThan(0));
    });

    test('falls back to SemVer when versionCodes are missing or equal', () {
      expect(compareVersions('1.2.0', null, '1.1.9', null), greaterThan(0));
      expect(compareVersions('v2.1.0', 10, '2.1.0', 10), 0);
      expect(compareVersions('2.0.0-beta.1', 0, '2.0.0', 0), lessThan(0));
      expect(compareVersions('3.0.10', 0, '3.0.2', 0), greaterThan(0));
    });
  });

  group('status and version action resolution', () {
    const latest = AppVersion(
      version: '3.2.0',
      versionCode: 320,
      releaseDate: '2026-12-18',
      channel: 'stable',
      changelog: [],
      artifacts: {},
    );

    const older = AppVersion(
      version: '3.0.0',
      versionCode: 300,
      releaseDate: '2026-08-04',
      channel: 'legacy',
      changelog: [],
      artifacts: {},
    );

    test('resolves install status correctly', () {
      expect(
        resolveInstallStatus(
          installed: InstalledAppInfo.notInstalled,
          latestVersion: latest,
        ),
        AppInstallStatus.notInstalled,
      );
      expect(
        resolveInstallStatus(
          installed: const InstalledAppInfo(
            isInstalled: true,
            versionName: '3.1.4',
            versionCode: 314,
          ),
          latestVersion: latest,
        ),
        AppInstallStatus.updateAvailable,
      );
      expect(
        resolveInstallStatus(
          installed: const InstalledAppInfo(
            isInstalled: true,
            versionName: '3.2.0',
            versionCode: 320,
          ),
          latestVersion: latest,
        ),
        AppInstallStatus.upToDate,
      );
      expect(
        resolveInstallStatus(
          installed: const InstalledAppInfo(
            isInstalled: true,
            versionName: '3.3.0',
            versionCode: 330,
          ),
          latestVersion: latest,
        ),
        AppInstallStatus.newerInstalled,
      );
    });

    test('detects downgrade accurately', () {
      const installed = InstalledAppInfo(
        isInstalled: true,
        versionName: '3.2.0',
        versionCode: 320,
      );
      expect(resolveVersionAction(installed: installed, targetVersion: older), VersionActionType.downgrade);
      expect(isDowngrade(installed: installed, targetVersion: older), isTrue);
      expect(resolveVersionAction(installed: installed, targetVersion: latest), VersionActionType.current);
      expect(isDowngrade(installed: installed, targetVersion: latest), isFalse);
    });
  });
}
