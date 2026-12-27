import 'package:flutter/material.dart';

/// Quick action tile shown on the Admin Home hub.
class AdminQuickAction {
  final String label;
  final String route;
  final IconData icon;

  const AdminQuickAction({
    required this.label,
    required this.route,
    required this.icon,
  });
}

/// All admin module shortcuts available from the Admin Home hub.
const List<AdminQuickAction> adminQuickActions = [
  AdminQuickAction(
    label: 'Appointments',
    route: '/admin/appointments',
    icon: Icons.event_note_rounded,
  ),
  AdminQuickAction(
    label: 'Block Schedule',
    route: '/admin/schedule-blocks',
    icon: Icons.event_busy_rounded,
  ),
  AdminQuickAction(
    label: 'Services',
    route: '/admin/services',
    icon: Icons.tune_rounded,
  ),
  AdminQuickAction(
    label: 'Stylists',
    route: '/admin/stylists',
    icon: Icons.people_outline_rounded,
  ),
  AdminQuickAction(
    label: 'Offers',
    route: '/admin/offers',
    icon: Icons.local_offer_outlined,
  ),
  AdminQuickAction(
    label: 'Broadcasts',
    route: '/admin/notifications',
    icon: Icons.notifications_active_outlined,
  ),
  AdminQuickAction(
    label: 'WOW Points',
    route: '/admin/wow-points',
    icon: Icons.stars_rounded,
  ),
  AdminQuickAction(
    label: 'Admin Profile',
    route: '/admin/profile',
    icon: Icons.badge_outlined,
  ),
  AdminQuickAction(
    label: 'Salon Settings',
    route: '/admin/salon-settings',
    icon: Icons.storefront_outlined,
  ),
  AdminQuickAction(
    label: 'Policies',
    route: '/admin/policies',
    icon: Icons.policy_outlined,
  ),
];