import 'dart:io';

import 'package:equatable/equatable.dart';

/// Input model for saving business setup.
/// UI collects these fields and passes them to [BusinessRepository.saveBusinessProfile].
class BusinessSetupRequest extends Equatable {
  const BusinessSetupRequest({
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
