/// Airport support contacts from `app_config/support`.
///
/// The document is written by airport staff. An unverified or empty document
/// must be shown as unavailable: the app does not invent phone numbers or
/// email addresses.
class SupportContact {
  const SupportContact({
    this.phone,
    this.email,
    this.emergencyPhone,
    this.address,
    this.verified = false,
  });

  final String? phone;
  final String? email;
  final String? emergencyPhone;
  final String? address;
  final bool verified;

  bool get hasAnyContact =>
      (phone ?? '').isNotEmpty ||
      (email ?? '').isNotEmpty ||
      (emergencyPhone ?? '').isNotEmpty ||
      (address ?? '').isNotEmpty;

  /// Contacts are shown only when staff have verified and published them.
  bool get isUsable => verified && hasAnyContact;

  factory SupportContact.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const SupportContact();
    return SupportContact(
      phone: (map['phone'] as String?)?.trim(),
      email: (map['email'] as String?)?.trim(),
      emergencyPhone: (map['emergencyPhone'] as String?)?.trim(),
      address: (map['address'] as String?)?.trim(),
      verified: (map['verified'] as bool?) ?? false,
    );
  }
}
