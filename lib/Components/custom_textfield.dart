// import 'package:flutter/material.dart';
// class CustomTextField extends StatelessWidget {
//   const CustomTextField({super.key, required this.controller, this.labelText, this.hintText, required this.boxHeight, this.keyboardType, this.obscureText});
//   final TextEditingController controller;
//   final String? labelText;
//   final String? hintText;
//   final bool? obscureText;
//   final double boxHeight;
//   final TextInputType? keyboardType;
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: boxHeight,
//       child: TextField(
//         obscureText: obscureText??false,
//         controller: controller,
//         style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w500),
//         keyboardType: keyboardType??TextInputType.text,
//         decoration: InputDecoration(
//           labelText: labelText,
//           labelStyle: const TextStyle(fontSize: 14, color: Colors.white),
//           hintText: hintText,
//           hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
//           enabledBorder: const OutlineInputBorder(
//             borderSide: BorderSide(color: Colors.grey, width: 2,),
//             borderRadius: BorderRadius.all(Radius.circular(12)),
//           ),
//           focusedBorder: const OutlineInputBorder(
//             borderSide: BorderSide(color: Colors.blue, width: 1,),
//             borderRadius: BorderRadius.all(Radius.circular(12)),
//           ),
//           // filled: true,
//         ),
//       ),
//     );
//   }
// }
