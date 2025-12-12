import 'package:flutter/material.dart';

class ErrorDetailsScreen extends StatelessWidget {
  final FlutterErrorDetails? errorDetails;
  const ErrorDetailsScreen({super.key, this.errorDetails});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        color: Colors.white,
        child: Text(
          'An error occurred:\n${errorDetails?.exceptionAsString()}',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}
