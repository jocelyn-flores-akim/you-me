import 'package:flutter/material.dart';

class Boutton extends StatelessWidget {
  final void Function()? onTap;
  final String text;
  const Boutton({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: EdgeInsets.all(15) ,
        margin: EdgeInsets.fromLTRB(125,5,125,4),
        child: Center(
          child:Text(text, style: TextStyle(color: Theme.of(context).colorScheme.secondary),)
        )
      ),
    );
  }
}