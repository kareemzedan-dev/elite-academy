import 'package:flutter/material.dart';

/// Quiz stack is Course Home → intro → question/result (and optionally review).
void popQuizToCourse(BuildContext context, {int extraPops = 0}) {
  final navigator = Navigator.of(context);
  final pops = 2 + extraPops;
  for (var i = 0; i < pops; i++) {
    if (!navigator.canPop()) break;
    navigator.pop();
  }
}
