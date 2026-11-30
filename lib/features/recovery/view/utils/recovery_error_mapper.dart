import 'package:found_it/core/localization/app_localizations.dart';
import 'package:found_it/features/recovery/domain/entities/recovery_failure.dart';

/// Maps a [RecoveryFailureType] to a localized user-facing error message.
String mapRecoveryErrorMessage(
  RecoveryFailureType type,
  AppLocalizations l10n,
) {
  return switch (type) {
    RecoveryFailureType.notVerified => l10n.recoveryErrorNotVerified,
    RecoveryFailureType.invalidState => l10n.recoveryErrorInvalidState,
    RecoveryFailureType.notAllowed => l10n.recoveryErrorNotAllowed,
    RecoveryFailureType.network => l10n.recoveryErrorNetwork,
    RecoveryFailureType.notFound ||
    RecoveryFailureType.unknown =>
      l10n.recoveryErrorGeneric,
  };
}
