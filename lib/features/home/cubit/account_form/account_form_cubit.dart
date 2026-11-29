import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/password_strength.dart';
import 'account_form_state.dart';

class AccountFormCubit extends Cubit<AccountFormState> {
  AccountFormCubit() : super(const AccountFormState());

  void togglePasswordVisibility() {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void selectCategory(int? categoryId) {
    emit(state.copyWith(selectedCategoryId: categoryId));
  }

  void selectService(String? service) {
    emit(state.copyWith(selectedService: service));
  }

  void setSaving(bool isSaving) {
    emit(state.copyWith(isSaving: isSaving));
  }

  void updatePasswordStrength(String password) {
    emit(state.copyWith(passwordStrength: PasswordStrength.score(password)));
  }
}
