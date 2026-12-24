import 'package:flutter/material.dart';

// ignore: must_be_immutable
class GestureButton extends StatelessWidget {
  final String text;
  final void Function()? onPressed;
  const GestureButton({super.key, required this.text, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return  GestureDetector(
              onTap: onPressed,
              child: Container(
                height: 50,
                width:330,
                decoration: BoxDecoration(
                  color: Colors.blue, 
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text(text)),
              ),
            );
  }
}