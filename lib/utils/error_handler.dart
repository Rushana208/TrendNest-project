import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum ErrorCategory { auth, network, database, unknown }

class AppError {
  final String message;
  final ErrorCategory category;
  final dynamic originalError;

  const AppError({
    required this.message,
    required this.category,
    this.originalError,
  });
}

class ErrorHandler {
  static AppError categorize(dynamic error) {
    if (error is FirebaseAuthException) {
      return _categorizeAuthError(error);
    } else if (error is FirebaseException) {
      return _categorizeFirestoreError(error);
    } else if (error is FormatException) {
      return AppError(
        message: 'Invalid data format received.',
        category: ErrorCategory.database,
        originalError: error,
      );
    }
    return AppError(
      message: 'Something went wrong. Please try again.',
      category: ErrorCategory.unknown,
      originalError: error,
    );
  }

  static AppError _categorizeAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return AppError(
          message: 'No account found with this email.',
          category: ErrorCategory.auth,
          originalError: e,
        );
      case 'wrong-password':
      case 'invalid-credential':
        return AppError(
          message: 'Invalid email or password.',
          category: ErrorCategory.auth,
          originalError: e,
        );
      case 'email-already-in-use':
        return AppError(
          message: 'An account already exists with this email.',
          category: ErrorCategory.auth,
          originalError: e,
        );
      case 'weak-password':
        return AppError(
          message: 'Password must be at least 6 characters.',
          category: ErrorCategory.auth,
          originalError: e,
        );
      case 'invalid-email':
        return AppError(
          message: 'Please enter a valid email address.',
          category: ErrorCategory.auth,
          originalError: e,
        );
      case 'too-many-requests':
        return AppError(
          message: 'Too many attempts. Please try again later.',
          category: ErrorCategory.auth,
          originalError: e,
        );
      case 'network-request-failed':
        return AppError(
          message: 'Network error. Check your connection.',
          category: ErrorCategory.network,
          originalError: e,
        );
      default:
        return AppError(
          message: e.message ?? 'Authentication failed.',
          category: ErrorCategory.auth,
          originalError: e,
        );
    }
  }

  static AppError _categorizeFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return AppError(
          message: 'You do not have permission to perform this action.',
          category: ErrorCategory.database,
          originalError: e,
        );
      case 'not-found':
        return AppError(
          message: 'The requested data was not found.',
          category: ErrorCategory.database,
          originalError: e,
        );
      case 'unavailable':
      case 'deadline-exceeded':
        return AppError(
          message: 'Service is temporarily unavailable. Please try again.',
          category: ErrorCategory.network,
          originalError: e,
        );
      default:
        return AppError(
          message: e.message ?? 'Database error occurred.',
          category: ErrorCategory.database,
          originalError: e,
        );
    }
  }

  static void showSnackBar(BuildContext context, AppError error) {
    final color = switch (error.category) {
      ErrorCategory.auth => Colors.orange,
      ErrorCategory.network => Colors.red,
      ErrorCategory.database => Colors.red,
      ErrorCategory.unknown => Colors.grey,
    };

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              switch (error.category) {
                ErrorCategory.auth => Icons.lock_outline,
                ErrorCategory.network => Icons.wifi_off,
                ErrorCategory.database => Icons.storage,
                ErrorCategory.unknown => Icons.error_outline,
              },
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(error.message)),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF2C2C54),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
