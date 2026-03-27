import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/api_client.dart';

String getErrorMessage(dynamic error) {
  if (error is String) return error;
  ApiException? apiError;
  if (error is DioException &&
      error.error is ApiException) {
    apiError = error.error as ApiException;
  } else if (error is ApiException) {
    apiError = error;
  }
  if (apiError != null) {
    switch (apiError.code) {
      case 'RIDE_NOT_FOUND': return 'Ride not found';
      case 'SEATS_FULL': return 'No seats available';
      case 'DUPLICATE_BOOKING': return 'Already booked this ride';
      case 'SELF_BOOKING': return 'Cannot book your own ride';
      case 'CANCELLATION_WINDOW_CLOSED': return 'Cannot cancel within 2 hours of departure';
      case 'INSUFFICIENT_BALANCE': return 'Insufficient wallet balance';
      case 'DRIVER_NOT_APPROVED': return 'Driver account pending approval';
      case 'ALREADY_CLAIMED': return 'Cashback already claimed';
      case 'BOOKING_NOT_FOUND': return 'Booking not found';
      default: return apiError.message;
    }
  }
  return 'Something went wrong. Please try again.';
}

void showErrorSnackbar(BuildContext context, dynamic error) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(getErrorMessage(error)),
    backgroundColor: Colors.red.shade700,
    behavior: SnackBarBehavior.floating,
  ));
}

void showSuccessSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message),
    backgroundColor: Colors.green.shade700,
    behavior: SnackBarBehavior.floating,
  ));
}
