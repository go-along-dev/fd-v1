import 'package:flutter/material.dart';
import 'package:go_along_app/models/chat_message.dart';
import 'package:go_along_app/models/ride.dart';
import 'package:go_along_app/models/ride_request.dart';
import 'package:go_along_app/models/transaction.dart';

class DummyData {
  DummyData._();

  // ---------------------------------------------------------------------------
  // Available rides (passenger view)
  // ---------------------------------------------------------------------------
  static List<RideModel> get availableRides => [
        RideModel(
          id: 'r1',
          driverName: 'Rahul Sharma',
          driverInitial: 'R',
          driverAvatarColor: Color(0xFF4CAF50),
          driverRating: 4.8,
          carModel: 'Honda City',
          carPlate: 'KA 01 AB 1234',
          carColor: 'White',
          carType: 'Sedan',
          from: 'Koramangala',
          to: 'Whitefield',
          time: '9:00 AM',
          pickupPoint: 'Sony Signal, Koramangala',
          phone: '+91 98765 00001',
          totalSeats: 3,
          bookedSeats: 1,
          distance: '18 km',
          bookingMode: BookingMode.fcfs,
          status: RideStatus.active,
          paymentMethod: PaymentMethod.wallet,
          rideCount: 142,
        ),
        RideModel(
          id: 'r2',
          driverName: 'Sneha Patil',
          driverInitial: 'S',
          driverAvatarColor: Color(0xFFE91E63),
          driverRating: 4.6,
          carModel: 'Swift Dzire',
          carPlate: 'KA 05 CD 5678',
          carColor: 'Silver',
          carType: 'Sedan',
          from: 'HSR Layout',
          to: 'Manyata Tech Park',
          time: '8:30 AM',
          pickupPoint: 'HSR BDA Complex',
          phone: '+91 98765 00002',
          totalSeats: 3,
          bookedSeats: 2,
          distance: '22 km',
          bookingMode: BookingMode.request,
          status: RideStatus.active,
          paymentMethod: PaymentMethod.upiCard,
          rideCount: 87,
        ),
        RideModel(
          id: 'r3',
          driverName: 'Amit Verma',
          driverInitial: 'A',
          driverAvatarColor: Color(0xFF2196F3),
          driverRating: 4.9,
          carModel: 'Innova',
          carPlate: 'KA 03 EF 9012',
          carColor: 'Black',
          carType: 'SUV',
          from: 'Indiranagar',
          to: 'Electronic City',
          time: '9:15 AM',
          pickupPoint: '100 Feet Road, Indiranagar',
          phone: '+91 98765 00003',
          totalSeats: 5,
          bookedSeats: 2,
          distance: '25 km',
          bookingMode: BookingMode.fcfs,
          status: RideStatus.active,
          paymentMethod: PaymentMethod.cash,
          rideCount: 210,
        ),
      ];

  // ---------------------------------------------------------------------------
  // Posted rides (driver view)
  // ---------------------------------------------------------------------------
  static List<RideModel> get postedRides => [
        RideModel(
          id: 'pr1',
          driverName: 'Abhinav Kumar',
          driverInitial: 'A',
          driverAvatarColor: Color(0xFF673AB7),
          driverRating: 4.8,
          carModel: 'Honda City',
          carPlate: 'KA 01 MN 4567',
          carColor: 'White',
          carType: 'Sedan',
          from: 'Koramangala',
          to: 'Whitefield',
          time: '9:00 AM',
          pickupPoint: 'Sony Signal, Koramangala',
          phone: '+91 98765 43210',
          totalSeats: 3,
          bookedSeats: 1,
          distance: '18 km',
          bookingMode: BookingMode.fcfs,
          status: RideStatus.active,
          paymentMethod: PaymentMethod.wallet,
          earnings: 120,
          rideCount: 56,
        ),
        RideModel(
          id: 'pr2',
          driverName: 'Abhinav Kumar',
          driverInitial: 'A',
          driverAvatarColor: Color(0xFF673AB7),
          driverRating: 4.8,
          carModel: 'Honda City',
          carPlate: 'KA 01 MN 4567',
          carColor: 'White',
          carType: 'Sedan',
          from: 'BTM Layout',
          to: 'MG Road',
          time: '6:30 PM',
          pickupPoint: 'BTM 2nd Stage Bus Stop',
          phone: '+91 98765 43210',
          totalSeats: 3,
          bookedSeats: 3,
          distance: '12 km',
          bookingMode: BookingMode.request,
          status: RideStatus.completed,
          paymentMethod: PaymentMethod.upiCard,
          earnings: 240,
          rideCount: 56,
        ),
      ];

  // ---------------------------------------------------------------------------
  // Passenger's booked rides
  // ---------------------------------------------------------------------------
  static List<RideModel> get myRidesPassenger => [
        RideModel(
          id: 'mr1',
          driverName: 'Rahul Sharma',
          driverInitial: 'R',
          driverAvatarColor: Color(0xFF4CAF50),
          driverRating: 4.8,
          carModel: 'Honda City',
          carPlate: 'KA 01 AB 1234',
          carColor: 'White',
          carType: 'Sedan',
          from: 'Koramangala',
          to: 'Whitefield',
          time: '9:00 AM',
          pickupPoint: 'Sony Signal, Koramangala',
          phone: '+91 98765 00001',
          totalSeats: 3,
          bookedSeats: 2,
          distance: '18 km',
          bookingMode: BookingMode.fcfs,
          status: RideStatus.confirmed,
          paymentMethod: PaymentMethod.wallet,
          tollAmount: 35,
          rideCount: 142,
        ),
        RideModel(
          id: 'mr2',
          driverName: 'Sneha Patil',
          driverInitial: 'S',
          driverAvatarColor: Color(0xFFE91E63),
          driverRating: 4.6,
          carModel: 'Swift Dzire',
          carPlate: 'KA 05 CD 5678',
          carColor: 'Silver',
          carType: 'Sedan',
          from: 'HSR Layout',
          to: 'Manyata Tech Park',
          time: '8:30 AM',
          pickupPoint: 'HSR BDA Complex',
          phone: '+91 98765 00002',
          totalSeats: 3,
          bookedSeats: 2,
          distance: '22 km',
          bookingMode: BookingMode.request,
          status: RideStatus.pending,
          paymentMethod: PaymentMethod.upiCard,
          rideCount: 87,
        ),
      ];

  // ---------------------------------------------------------------------------
  // Ride requests (driver receives these)
  // ---------------------------------------------------------------------------
  static List<RideRequest> get rideRequests => const [
        RideRequest(
          name: 'Priya Nair',
          initial: 'P',
          avatarColor: Color(0xFFFF9800),
          timeAgo: '5 min ago',
          from: 'Koramangala',
          to: 'Whitefield',
          price: '\u20B9120',
          status: RideRequestStatus.pending,
        ),
        RideRequest(
          name: 'Karan Mehta',
          initial: 'K',
          avatarColor: Color(0xFF009688),
          timeAgo: '12 min ago',
          from: 'HSR Layout',
          to: 'Whitefield',
          price: '\u20B9100',
          status: RideRequestStatus.pending,
        ),
      ];

  // ---------------------------------------------------------------------------
  // Feed rides (same as available but with extra fields populated)
  // ---------------------------------------------------------------------------
  static List<RideModel> get feedRides => [
        RideModel(
          id: 'f1',
          driverName: 'Rahul Sharma',
          driverInitial: 'R',
          driverAvatarColor: Color(0xFF4CAF50),
          driverRating: 4.8,
          carModel: 'Honda City',
          carPlate: 'KA 01 AB 1234',
          carColor: 'White',
          carType: 'Sedan',
          from: 'Koramangala',
          to: 'Whitefield',
          time: '9:00 AM',
          pickupPoint: 'Sony Signal, Koramangala',
          phone: '+91 98765 00001',
          totalSeats: 3,
          bookedSeats: 1,
          distance: '18 km',
          bookingMode: BookingMode.fcfs,
          status: RideStatus.active,
          paymentMethod: PaymentMethod.wallet,
          tollAmount: 35,
          earnings: 120,
          rideCount: 142,
        ),
        RideModel(
          id: 'f2',
          driverName: 'Sneha Patil',
          driverInitial: 'S',
          driverAvatarColor: Color(0xFFE91E63),
          driverRating: 4.6,
          carModel: 'Swift Dzire',
          carPlate: 'KA 05 CD 5678',
          carColor: 'Silver',
          carType: 'Sedan',
          from: 'HSR Layout',
          to: 'Manyata Tech Park',
          time: '8:30 AM',
          pickupPoint: 'HSR BDA Complex',
          phone: '+91 98765 00002',
          totalSeats: 3,
          bookedSeats: 2,
          distance: '22 km',
          bookingMode: BookingMode.request,
          status: RideStatus.active,
          paymentMethod: PaymentMethod.upiCard,
          tollAmount: 50,
          earnings: 180,
          rideCount: 87,
        ),
        RideModel(
          id: 'f3',
          driverName: 'Amit Verma',
          driverInitial: 'A',
          driverAvatarColor: Color(0xFF2196F3),
          driverRating: 4.9,
          carModel: 'Innova',
          carPlate: 'KA 03 EF 9012',
          carColor: 'Black',
          carType: 'SUV',
          from: 'Indiranagar',
          to: 'Electronic City',
          time: '9:15 AM',
          pickupPoint: '100 Feet Road, Indiranagar',
          phone: '+91 98765 00003',
          totalSeats: 5,
          bookedSeats: 2,
          distance: '25 km',
          bookingMode: BookingMode.fcfs,
          status: RideStatus.active,
          paymentMethod: PaymentMethod.cash,
          tollAmount: 45,
          earnings: 200,
          rideCount: 210,
        ),
      ];

  // ---------------------------------------------------------------------------
  // Transactions
  // ---------------------------------------------------------------------------
  static List<TransactionModel> get transactions => const [
        TransactionModel(
          title: 'Ride from Koramangala to Whitefield',
          date: 'Mar 20, 2026',
          amount: '+\u20B9120',
          isCredit: true,
        ),
        TransactionModel(
          title: 'Ride from BTM to MG Road',
          date: 'Mar 18, 2026',
          amount: '+\u20B9240',
          isCredit: true,
        ),
        TransactionModel(
          title: 'Withdrawal to Bank',
          date: 'Mar 15, 2026',
          amount: '-\u20B91,000',
          isCredit: false,
        ),
        TransactionModel(
          title: 'Toll Reimbursement - Whitefield',
          date: 'Mar 14, 2026',
          amount: '+\u20B935',
          isCredit: true,
        ),
      ];

  // ---------------------------------------------------------------------------
  // Chat messages
  // ---------------------------------------------------------------------------
  static List<ChatMessage> get chatMessages => const [
        ChatMessage(
          text: 'Hi! I booked a seat on your 9 AM ride to Whitefield.',
          isSent: false,
          timestamp: 'Today, 8:15 AM',
        ),
        ChatMessage(
          text: 'Hey! Great, see you at Sony Signal.',
          isSent: true,
        ),
        ChatMessage(
          text: 'Sure. Will you be there by 8:55?',
          isSent: false,
        ),
        ChatMessage(
          text: 'Yes, I usually reach 5 min early. Look for the white Honda City.',
          isSent: true,
        ),
        ChatMessage(
          text: 'Perfect. Is there space for a small backpack in the trunk?',
          isSent: false,
          timestamp: 'Today, 8:22 AM',
        ),
        ChatMessage(
          text: 'Absolutely, plenty of room.',
          isSent: true,
        ),
        ChatMessage(
          text: 'Awesome, thanks! On my way now.',
          isSent: false,
        ),
        ChatMessage(
          text: 'See you soon!',
          isSent: true,
        ),
      ];
}
