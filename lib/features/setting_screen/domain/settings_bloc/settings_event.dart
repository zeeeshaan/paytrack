import 'dart:io';

import 'package:equatable/equatable.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads live profile, business, logo URL, and receipt design from Supabase.
class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

/// Refreshes receipt/client/revenue stats without reloading the whole screen.
class SettingsRefresh extends SettingsEvent {
  const SettingsRefresh();
}

/// Updates displayed receipt design from in-memory store (no network).
class SettingsReceiptDesignUpdated extends SettingsEvent {
  const SettingsReceiptDesignUpdated();
}

/// Updates user profile name and phone in Supabase.
class SettingsProfileUpdateSubmitted extends SettingsEvent {
  const SettingsProfileUpdateSubmitted({
    required this.fullName,
    required this.phone,
  });

  final String fullName;
  final String phone;

  @override
  List<Object?> get props => [fullName, phone];
}

/// Updates business info in Supabase.
class SettingsBusinessUpdateSubmitted extends SettingsEvent {
  const SettingsBusinessUpdateSubmitted({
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

/// Updates only business logo in Supabase Storage.
class SettingsBusinessLogoUpdateSubmitted extends SettingsEvent {
  const SettingsBusinessLogoUpdateSubmitted(this.logoFile);

  final File logoFile;

  @override
  List<Object?> get props => [logoFile];
}

/// Signs user out and clears remember-me preference.
class SettingsLogoutSubmitted extends SettingsEvent {
  const SettingsLogoutSubmitted();
}
