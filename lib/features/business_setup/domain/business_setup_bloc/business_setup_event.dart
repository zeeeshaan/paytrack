import 'dart:io';

import 'package:equatable/equatable.dart';

/// All actions that can happen on the business setup screen.
sealed class BusinessSetupEvent extends Equatable {
  const BusinessSetupEvent();

  @override
  List<Object?> get props => [];
}

/// Fired when user taps "Save & Continue".
class BusinessSetupSubmitted extends BusinessSetupEvent {
  const BusinessSetupSubmitted({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.currency,
    this.logoFile,
  });

  final String name;
  final String email;
  final String phone;
  final String address;
  final String currency;
  final File? logoFile;

  @override
  List<Object?> get props => [
        name,
        email,
        phone,
        address,
        currency,
        logoFile,
      ];
}
