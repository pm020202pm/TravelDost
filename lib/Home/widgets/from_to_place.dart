import 'package:flutter/material.dart';

class FromToPlace extends StatelessWidget {
  FromToPlace({super.key, required this.boxWidth, required this.fromPlace, required this.toPlace, required this.vehicle, this.padding=70});
  final double boxWidth;
  final String fromPlace;
  final String toPlace;
  final String vehicle;
  final double padding;
  TextStyle style = TextStyle(fontSize: 11, color: Colors.grey[800], fontWeight: FontWeight.w600,);
  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    double fromPlaceWidth = textSize(fromPlace, style).width;
    if(fromPlaceWidth>screenSize.width*0.5-padding) {
      fromPlaceWidth = screenSize.width*0.5-padding;
    }
    return SizedBox(
      width: boxWidth,
      child: Row(
        children: [
          Container(
            alignment: Alignment.centerLeft,
            width:fromPlaceWidth+8,
            child: Text(fromPlace, style: style, overflow: TextOverflow.ellipsis,maxLines: 1),
          ),
          const SizedBox(width: 3),
          const Icon(Icons.linear_scale, color: Colors.grey),
          const SizedBox(width: 3),
          Image.asset('assets/$vehicle.png', width: 18,),
          const SizedBox(width: 3),
          const Icon(Icons.linear_scale, color: Colors.grey),
          const SizedBox(width: 3),
          Container(
            alignment: Alignment.centerLeft,
            width: boxWidth-fromPlaceWidth-30-48-8,
            child: Text(toPlace, style: style, overflow: TextOverflow.ellipsis,maxLines: 1, textAlign: TextAlign.end),
          ),
        ],),
    );
  }
}

Size textSize(String text, TextStyle style) {
  final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style), maxLines: 1, textDirection: TextDirection.ltr)
    ..layout(minWidth: 0, maxWidth: double.infinity);
  return textPainter.size;
}
