import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum LiveBackgroundEffectType { none, blur, strongBlur, color }

/// Clean state representation for the host's virtual background selection.
/// [color] is only meaningful when [type] is [LiveBackgroundEffectType.color].
class LiveBackgroundEffectSelection extends Equatable {
  final LiveBackgroundEffectType type;
  final Color? color;

  const LiveBackgroundEffectSelection._(this.type, this.color);

  const LiveBackgroundEffectSelection.none()
    : this._(LiveBackgroundEffectType.none, null);

  const LiveBackgroundEffectSelection.blur()
    : this._(LiveBackgroundEffectType.blur, null);

  const LiveBackgroundEffectSelection.strongBlur()
    : this._(LiveBackgroundEffectType.strongBlur, null);

  const LiveBackgroundEffectSelection.color(Color color)
    : this._(LiveBackgroundEffectType.color, color);

  @override
  List<Object?> get props => [type, color];
}
