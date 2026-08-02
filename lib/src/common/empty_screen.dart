import 'package:flutter/material.dart';

class EmptyScreen extends StatelessWidget {
  final String _text;

  const EmptyScreen({super.key, required String text}) : _text = text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.sentiment_dissatisfied,
            size: 150,
            color: const Color(0xFF00D4FF).withOpacity(0.5),
          ),
          const Divider(
            height: 18,
            color: Colors.transparent,
          ),
          Text(
            _text,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Color(0xFF8B8BA3),
            ),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }
}
