import 'package:flutter/material.dart';
class CustomTextField extends StatelessWidget {
  const CustomTextField({super.key, required this.controller, this.labelText, this.hintText, required this.boxHeight, this.keyboardType, this.obscureText});
  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final bool? obscureText;
  final double boxHeight;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: boxHeight,
      child: TextField(
        obscureText: obscureText??false,
        controller: controller,
        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
        keyboardType: keyboardType??TextInputType.text,
        decoration: InputDecoration(
          fillColor: Colors.green,
          labelText: labelText,
          labelStyle: const TextStyle(fontSize: 14, color: Colors.white),
          hintText: hintText,
          hintStyle: const TextStyle(fontSize: 13, color: Colors.white),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 2,),
            // borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 2,),
            // borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          filled: true,
        ),
      ),
    );
  }
}
