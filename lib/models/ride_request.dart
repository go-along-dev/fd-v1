import 'package:flutter/material.dart';

enum RideRequestStatus { pending, accepted, declined }

class RideRequest {
  final String name;
  final String initial;
  final Color? avatarColor;
  final String timeAgo;
  final String from;
  final String to;
  final String price;
  final RideRequestStatus status;

  const RideRequest({
    required this.name,
    required this.initial,
    this.avatarColor,
    required this.timeAgo,
    required this.from,
    required this.to,
    required this.price,
    required this.status,
  });
}
