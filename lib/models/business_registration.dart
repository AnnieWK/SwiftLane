import 'dart:typed_data';

class BusinessRegistration {
  final String businessName;
  final String businessType;
  final String registrationNumber;
  final String taxNumber;
  final String ownerName;
  final String contactPerson;
  final String phone;
  final String email;
  final String address;
  final double latitude;
  final double longitude;
  final String description;
  final String operatingHours;
  final String? website;
  final String? socialMedia;
  final String password;
  final Uint8List logo;
  final List<Uint8List> businessDocuments;
  final List<Uint8List> verificationDocuments;

  const BusinessRegistration({
    required this.businessName,
    required this.businessType,
    required this.registrationNumber,
    required this.taxNumber,
    required this.ownerName,
    required this.contactPerson,
    required this.phone,
    required this.email,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.operatingHours,
    this.website,
    this.socialMedia,
    required this.password,
    required this.logo,
    required this.businessDocuments,
    required this.verificationDocuments,
  });
}
