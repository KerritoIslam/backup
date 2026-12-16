import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class NavigationItemEntity extends Equatable {
  final String title;
  final String route;
  final IconData icon;
  final Color color;

  const NavigationItemEntity({
    required this.title,
    required this.route,
    required this.icon,
    required this.color,
  });

  @override
  List<Object?> get props => [title, route, icon, color];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NavigationItemEntity &&
        other.title == title &&
        other.route == route;
  }

  @override
  int get hashCode => title.hashCode ^ route.hashCode;

  @override
  String toString() {
    return 'NavigationItemEntity(title: $title, route: $route)';
  }
} 