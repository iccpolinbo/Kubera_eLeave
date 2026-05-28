import 'package:flutter/material.dart';
import 'config/flavor_config.dart';
import 'main.dart';

void main() {
  FlavorConfig.instance = FlavorConfig(
    flavor: Flavor.development,
    name: 'Development',
  );
  runApp(const MyApp());
}
