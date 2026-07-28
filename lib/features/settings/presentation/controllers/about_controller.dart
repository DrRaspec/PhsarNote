import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/core/widgets/app_snackbar.dart';
import 'package:phsar_note/features/settings/developer_contact.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutController extends GetxController {
  final version = '—'.obs;
  final buildNumber = ''.obs;

  String get versionLabel {
    final build = buildNumber.value;
    return '${LocaleKeys.version.tr} ${version.value}'
        '${build.isEmpty ? '' : ' ($build)'}';
  }

  @override
  void onInit() {
    super.onInit();
    loadPackageInfo();
  }

  Future<void> loadPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      version.value = info.version;
      buildNumber.value = info.buildNumber;
    } catch (_) {
      version.value = '—';
      buildNumber.value = '';
    }
  }

  Future<void> openPortfolio() =>
      _open(Uri.parse(DeveloperContact.portfolioUrl));

  Future<void> openGitHub() => _open(Uri.parse(DeveloperContact.githubUrl));

  Future<void> emailDeveloper() => _open(
    Uri(
      scheme: 'mailto',
      path: DeveloperContact.email,
      queryParameters: const {'subject': 'PhsarNote Feedback'},
    ),
  );

  Future<void> callDeveloper() =>
      _open(Uri(scheme: 'tel', path: DeveloperContact.phone));

  void openPrivacyPolicy() {
    // TODO(Yong Bunleng): Navigate to the Privacy Policy page once it exists.
    AppSnackbar.info(
      title: LocaleKeys.privacyPolicyUnavailable.tr,
      message: LocaleKeys.privacyPolicyUnavailableMessage.tr,
    );
  }

  Future<void> _open(Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: uri.scheme == 'http' || uri.scheme == 'https'
            ? LaunchMode.externalApplication
            : LaunchMode.platformDefault,
      );
      if (launched) return;
    } catch (_) {
      // The same user-facing message is appropriate for launch exceptions.
    }
    AppSnackbar.info(
      title: LocaleKeys.couldNotOpenLink.tr,
      message: LocaleKeys.tryAgainLater.tr,
    );
  }
}
