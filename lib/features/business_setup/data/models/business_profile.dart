import 'package:equatable/equatable.dart';

/// Business profile stored in Supabase `businesses` table.
class BusinessProfile extends Equatable {
  const BusinessProfile({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.currency,
    this.logoUrl,
  });

  final String id;
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String currency;
  final String? logoUrl;

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    return BusinessProfile(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      address: json['address'] as String,
      currency: json['currency'] as String? ?? 'USD',
      logoUrl: json['logo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'currency': currency,
      'logo_url': logoUrl,
    };
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        email,
        phone,
        address,
        currency,
        logoUrl,
      ];
}
