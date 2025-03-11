import 'package:flutter/material.dart';
class BatchesChips extends StatefulWidget {
  final String value;
  final String groupValue;
  final Function() onTap;
  const BatchesChips({super.key, required this.value, required this.groupValue, required this.onTap});

  @override
  State<BatchesChips> createState() => _BatchesChipsState();
}

class _BatchesChipsState extends State<BatchesChips> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8,top: 8),
      child: InkWell(
        radius: 12,
        onTap:widget.onTap,
        child: Container(
          padding: EdgeInsets.all(8),
          decoration:BoxDecoration(
              color:widget.groupValue==widget.value? Colors.blue.shade100:Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(width: 1,color: widget.groupValue==widget.value? Colors.blue.shade400:Colors.grey.shade400)
          ),
          child: Text(widget.value, style: TextStyle(color: widget.groupValue==widget.value? Colors.blue.shade800:Colors.grey.shade700),),
        ),
      ),
    );
  }
}

