import '../core/utils/json_parsers.dart';
import 'item.dart';
import 'user.dart';

class Proposal {
  const Proposal({
    required this.id,
    required this.status,
    this.message,
    this.meetingPoint,
    this.meetingDate,
    this.proposer,
    this.receiver,
    this.offeredItem,
    this.requestedItem,
    this.createdAt,
  });

  final int id;
  final String status;
  final String? message;
  final String? meetingPoint;
  final DateTime? meetingDate;
  final User? proposer;
  final User? receiver;
  final Item? offeredItem;
  final Item? requestedItem;
  final DateTime? createdAt;

  factory Proposal.fromJson(Map<String, dynamic> json) {
    return Proposal(
      id: parseInt(json['id']) ?? 0,
      status: json['status'] as String? ?? 'pendiente',
      message: json['message'] as String?,
      meetingPoint: json['meeting_point'] as String?,
      meetingDate: json['meeting_date'] != null
          ? DateTime.tryParse(json['meeting_date'].toString())
          : null,
      proposer: json['proposer'] != null
          ? User.fromJson(json['proposer'] as Map<String, dynamic>)
          : null,
      receiver: json['receiver'] != null
          ? User.fromJson(json['receiver'] as Map<String, dynamic>)
          : null,
      offeredItem: json['offered_item'] != null
          ? Item.fromJson(json['offered_item'] as Map<String, dynamic>)
          : null,
      requestedItem: json['requested_item'] != null
          ? Item.fromJson(json['requested_item'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}
