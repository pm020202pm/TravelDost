import 'package:flutter/material.dart';
class LeavingAt extends StatelessWidget {
  const LeavingAt({super.key, required this.time, required this.date});
  final String time;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('Leaving at ', style: const TextStyle(fontSize: 12),),
        Text(time, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),),
        Text(' on ', style: const TextStyle(fontSize: 12),),
        Text(date, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),),
      ],
    );
  }
}
