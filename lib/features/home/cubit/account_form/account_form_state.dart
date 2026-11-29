import 'package:equatable/equatable.dart';

class AccountFormState extends Equatable {
  final int? selectedCategoryId;
  final String? selectedService;
  final bool isPasswordVisible;
  final double passwordStrength;
  final bool isSaving;

  const AccountFormState({
    this.selectedCategoryId,
    this.selectedService,
    this.isPasswordVisible = false,
    this.passwordStrength = 0.0,
    this.isSaving = false,
  });

  AccountFormState copyWith({
    int? selectedCategoryId,
    String? selectedService,
    bool? isPasswordVisible,
    double? passwordStrength,
    bool? isSaving,
  }) {
    return AccountFormState(
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      selectedService: selectedService ?? this.selectedService,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      passwordStrength: passwordStrength ?? this.passwordStrength,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props =>
      [selectedCategoryId, selectedService, isPasswordVisible, passwordStrength, isSaving];
}
