import 'package:flutter/material.dart';
import '../core/api_client.dart';

String getErrorMessage(dynamic error) {
  if (error is ApiException) {
    switch (error.code) {
      case 'RIDE_NOT_FOUND':
        return 'Ride not found';
      case 'SEATS_FULL':
        return 'No seats available on this ride';
      case 'DUPLICATE_BOOKING':
        return 'You have already booked this ride';
      case 'SELF_BOOKING':
        return 'You cannot book your own ride';
      case 'CANCELLATION_WINDOW_CLOSED':
        return 'Cannot cancel within 2 hours of departure';
      case 'INSUFFICIENT_BALANCE':
        return 'Insufficient wallet balance';
      case 'DRIVER_NOT_APPROVED':
        return 'Your driver account is pending approval';
      case 'ALREADY_CLAIMED':
        return 'Cashback already claimed for this ride';
      case 'BOOKING_NOT_FOUND':
        return 'Booking not found';
      case 'DRIVER_NOT_FOUND':
        return 'Driver profile not found';
      default:
        return error.message;
    }
  }
  return 'Something went wrong. Please try again.';
}

void showErrorSnackbar(BuildContext context, dynamic error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(getErrorMessage(error)),
      backgroundColor: Colors.red,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
    ),
  );
}

void showSuccessSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.green,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ),
  );
}
