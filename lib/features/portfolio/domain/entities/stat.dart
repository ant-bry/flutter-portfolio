import 'package:equatable/equatable.dart';

/// A headline number in the hero strip ("5+ years", "12 apps shipped", ...).
class Stat extends Equatable {
  const Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  List<Object?> get props => [value, label];
}
