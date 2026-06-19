import 'dart:io';

import 'package:equatable/equatable.dart';

/// Input for updating business info from settings screen.
class UpdateBusinessRequest extends Equatable {
  const UpdateBusinessRequest({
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
