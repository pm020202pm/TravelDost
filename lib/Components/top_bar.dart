import 'package:flutter/material.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('Travel', style: TextStyle(color: Colors.deepPurple,fontWeight: FontWeight.w900, fontSize: 45,fontFamily: 'Aloevera',),),
          Column(
            children: [
              Text('Dost', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.w500,fontStyle: FontStyle.italic, fontSize: 32,fontFamily: 'Aloevera'),),
              SizedBox(height: 4,)
            ],
          ),
        ],
      ),
    );
  }
}
