enum AccountType { customer, rider, business, staff }

extension AccountTypeLabel on AccountType {
  String get label => switch (this) {
        AccountType.customer => 'Customer',
        AccountType.rider => 'Rider (courier)',
        AccountType.business => 'Business',
        AccountType.staff => 'SwiftLane staff',
      };
}

class SwiftLaneUser {
  final String uid;
  final String fullName;
  final String phone;
  final String email;
  final AccountType accountType;
  final DateTime? dateOfBirth;
  final bool hasLicense;
  final String? licenseNumber;
  final DateTime? licenseExpiry;
  final bool isStudent;
  final String? schoolName;
  final String? studentProofReference;
  final bool studentVerified;

  SwiftLaneUser({
    required this.uid,
    required this.fullName,
    required this.phone,
    required this.email,
    this.accountType = AccountType.customer,
    this.dateOfBirth,
    this.hasLicense = false,
    this.licenseNumber,
    this.licenseExpiry,
    this.isStudent = false,
    this.schoolName,
    this.studentProofReference,
    this.studentVerified = false,
  });

  bool get isRider => accountType == AccountType.rider;
  bool get isStaff => accountType == AccountType.staff;
  bool get isBusiness => accountType == AccountType.business;
  bool get usesStaffPortal => isRider || isStaff;

  int? ageOn(DateTime date) {
    final birthDate = dateOfBirth;
    if (birthDate == null) return null;
    var age = date.year - birthDate.year;
    if (date.month < birthDate.month ||
        (date.month == birthDate.month && date.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  bool hasValidLicenseOn(DateTime date) {
    return hasLicense &&
        licenseNumber?.trim().isNotEmpty == true &&
        licenseExpiry?.isAfter(date) == true;
  }

  bool get hasValidLicense => hasValidLicenseOn(DateTime.now());
  bool get isBicycleOnlyRider => isRider && !hasValidLicense;

  bool educationBenefitEligibleOn(DateTime date) {
    final age = ageOn(date);
    return isRider &&
        age != null &&
        age >= 18 &&
        age <= 25 &&
        isStudent &&
        schoolName?.trim().isNotEmpty == true &&
        studentVerified;
  }

  bool get educationBenefitEligible =>
      educationBenefitEligibleOn(DateTime.now());
  double get earningsShare => educationBenefitEligible ? 0.9 : 0.7;

  factory SwiftLaneUser.fromMap(Map<String, dynamic> map, String uid) {
    final type = switch (map['accountType']) {
      'rider' => AccountType.rider,
      'staff' => AccountType.staff,
      'business' => AccountType.business,
      _ => AccountType.customer,
    };
    return SwiftLaneUser(
      uid: uid,
      fullName: map['fullName'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      accountType: type,
      dateOfBirth: DateTime.tryParse(map['dateOfBirth'] ?? ''),
      hasLicense: map['hasLicense'] ?? false,
      licenseNumber: map['licenseNumber'],
      licenseExpiry: DateTime.tryParse(map['licenseExpiry'] ?? ''),
      isStudent: map['isStudent'] ?? false,
      schoolName: map['schoolName'],
      studentProofReference: map['studentProofReference'],
      studentVerified: map['studentVerified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'accountType': accountType.name,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'hasLicense': hasLicense,
        'licenseNumber': licenseNumber,
        'licenseExpiry': licenseExpiry?.toIso8601String(),
        'isStudent': isStudent,
        'schoolName': schoolName,
        'studentProofReference': studentProofReference,
        'studentVerified': studentVerified,
      };
}
