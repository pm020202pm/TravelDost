import 'package:flutter/material.dart';

import '../../misc_widgets.dart';
Widget dataTile1(IconData icon, String label,String val){
  return Container(
    padding: EdgeInsets.symmetric(vertical: 18, horizontal: 15),
    decoration: BoxDecoration(
        color: Colors.grey.shade200
    ),
    child: Row(
      children: [
        Icon(icon),
        gap(0,8),
        Text(label,style: TextStyle(color: Colors.grey.shade500),),
        Spacer(),
        Text(val,style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}