// Single entry point for the Material library.
//
// Flutter 3.47+ moved Material to package:material_ui, but GetX 4.7.x still
// builds on package:flutter/material.dart, and the two libraries define
// separate (incompatible) types. Every file in the app imports Material from
// here, so migrating later is a one-line change once GetX supports
// material_ui.
// ignore_for_file: deprecated_member_use
export 'package:flutter/material.dart';
