import 'package:flutter/material.dart';

import '../../misc_widgets.dart';
Widget dataTile2(IconData icon, String label,IconData? trailingIcon, Function() onTap){
  return Material(
    child: Container(
      padding: EdgeInsets.symmetric(vertical:8, horizontal: 15),
      decoration: BoxDecoration(
          color: Colors.grey.shade200
      ),
      child: Row(
        children: [
          Icon(icon),
          gap(0,8),
          Text(label,style: TextStyle(color: Colors.grey.shade800),),
          Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                splashColor: Colors.blue.shade100,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(trailingIcon, color: Colors.blue, size: 22,),
                ),
              ),
            ),
          )
        ],
      ),
    ),
  );
}