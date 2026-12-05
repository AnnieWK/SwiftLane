import 'dart:typed_data';

import 'ride_request.dart';

enum DeliveryStatus {
  available,
  accepted,
  pickedUp,
  inTransit,
  awaitingCustomerProof,
  delivered,
}

extension DeliveryStatusLabel on DeliveryStatus {
  String get label => switch (this) {
        DeliveryStatus.available => 'Available',
        DeliveryStatus.accepted => 'Accepted',
        DeliveryStatus.pickedUp => 'Parcel picked up',
        DeliveryStatus.inTransit => 'In transit',
        DeliveryStatus.awaitingCustomerProof =>
          'Awaiting customer confirmation',
        DeliveryStatus.delivered => 'Delivered',
      };
}

class DeliveryJob {
  final RideRequest request;
  final String customerId;
  final DeliveryStatus status;
  final String? riderId;
  final Uint8List? riderProof;
  final Uint8List? customerProof;
  final String? riderProofPath;
  final String? customerProofPath;
  final bool isDemo;

  const DeliveryJob({
    required this.request,
    required this.customerId,
    this.status = DeliveryStatus.available,
    this.riderId,
    this.riderProof,
    this.customerProof,
    this.riderProofPath,
    this.customerProofPath,
    this.isDemo = false,
  });

  bool get hasRiderProof => riderProof != null || riderProofPath != null;
  bool get hasCustomerProof => customerProof != null || customerProofPath != null;
  bool get isComplete => status == DeliveryStatus.delivered;

  DeliveryJob copyWith({
    DeliveryStatus? status,
    String? riderId,
    Uint8List? riderProof,
    Uint8List? customerProof,
    String? riderProofPath,
    String? customerProofPath,
  }) {
    return DeliveryJob(
      request: request,
      customerId: customerId,
      status: status ?? this.status,
      riderId: riderId ?? this.riderId,
      riderProof: riderProof ?? this.riderProof,
      customerProof: customerProof ?? this.customerProof,
      riderProofPath: riderProofPath ?? this.riderProofPath,
      customerProofPath: customerProofPath ?? this.customerProofPath,
      isDemo: isDemo,
    );
  }
}
