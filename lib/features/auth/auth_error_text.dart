import '../../l10n/app_localizations.dart';
import 'cubit/auth_cubit/cubit.dart';

/// Turns an [AuthErrors] code into localized text. Unknown messages are
/// returned unchanged.
String localizeAuthError(AppLocalizations l10n, String error) {
  switch (error) {
    case AuthErrors.incorrectPassword:
      return l10n.errorIncorrectPassword;
    case AuthErrors.invalidCredentials:
      return l10n.errorInvalidCredentials;
    case AuthErrors.usernameExists:
      return l10n.errorUsernameExists;
    case AuthErrors.noSession:
      return l10n.errorUserNotLoggedIn;
    default:
      return error;
  }
}
