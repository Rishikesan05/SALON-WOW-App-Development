import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/application/auth_providers.dart';
import '../../booking/application/booking_providers.dart';
import '../../booking/data/booking_models.dart';
import '../../customer_offers/application/customer_offers_providers.dart';
import '../../customer_offers/data/customer_offer_models.dart';
import '../../services/application/services_providers.dart';
import '../../services/data/service_models.dart';
import 'widgets/home_content_sections.dart';
import 'widgets/home_top_sections.dart';

/// Screen 15 - Customer Home. Greeting, loyalty tier and AI credits come from
/// the signed-in session; appointment, service and offer cards are sample data
/// until those modules are wired to the API.
class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  int _tab = 0;

  static const _tabs = [
    (Icons.home_rounded, 'Home'),
    (Icons.content_cut_rounded, 'Services'),
    (Icons.local_offer_outlined, 'Offers'),
    (Icons.calendar_today_outlined, 'Bookings'),
    (Icons.person_outline_rounded, 'Profile'),
  ];

  void _onTab(int i) {
    if (i == 0) return;
    if (i == 1) {
      context.push('/services');
      return;
    }
    if (i == 2) {
      context.push('/customer/offers');
      return;
    }
    if (i == 3) {
      context.push('/bookings');
      return;
    }
    if (i == 4) {
      _showProfileSheet();
      return;
    }
  }

  void _showProfileSheet() {
    final user = ref.read(sessionProvider)?.user;
    final showAdminShortcuts =
        user == null || user.role.toUpperCase() == 'ADMIN';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user?.fullName ?? 'Guest',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (user != null) ...[
                const SizedBox(height: 4),
                Text(user.email,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13, color: AppColors.neutralSubtext)),
                Text(user.phone,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13, color: AppColors.neutralSubtext)),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('customer_profile_entry_button'),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    context.push('/profile');
                  },
                  icon: const Icon(Icons.person_outline_rounded, size: 18),
                  label: const Text('View My Profile'),
                ),
              ),
              const SizedBox(height: 10),
              if (showAdminShortcuts) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('admin_home_entry_button'),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/admin/home');
                    },
                    icon: const Icon(Icons.dashboard_customize_outlined, size: 18),
                    label: const Text('Admin · Home Dashboard'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/admin/services');
                    },
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: const Text('Admin · Customise Services'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/admin/schedule-blocks');
                    },
                    icon: const Icon(Icons.event_busy_rounded, size: 18),
                    label: const Text('Admin · Block Schedule'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/admin/stylists');
                    },
                    icon: const Icon(Icons.people_outline_rounded, size: 18),
                    label: const Text('Admin · Stylist Management'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/admin/offers');
                    },
                    icon: const Icon(Icons.local_offer_outlined, size: 18),
                    label: const Text('Admin · Customise Offers'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('admin_appointments_profile_button'),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/admin/appointments');
                    },
                    icon: const Icon(Icons.event_note_rounded, size: 18),
                    label: const Text('Admin · Appointments'),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(sessionProvider.notifier).clear();
                    Navigator.of(sheetContext).pop();
                    context.go('/login');
                  },
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Log out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider)?.user;
    CustomerAppointment? nextAppointment;
    List<SalonService>? liveServices;
    CustomerOffer? featuredOffer;

    if (user != null) {
      final apptsAsync = ref.watch(myAppointmentsProvider);
      final upcoming = apptsAsync.valueOrNull
              ?.where((a) => a.isUpcoming)
              .toList() ??
          const <CustomerAppointment>[];
      if (upcoming.isNotEmpty) {
        nextAppointment = upcoming.first;
      }
      liveServices = ref
          .watch(servicesListProvider(const ServiceQuery(isActive: true)))
          .valueOrNull;
      final liveOffers = ref.watch(customerOffersProvider).valueOrNull;
      if (liveOffers != null && liveOffers.isNotEmpty) {
        featuredOffer = liveOffers.first;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                  children: [
                    HomeTopBar(
                      onNotifications: () => context.push('/notifications'),
                      onProfile: _showProfileSheet,
                    ),
                    const SizedBox(height: 12),
                    HomeGreeting(user: user),
                    const SizedBox(height: 16),
                    BookAppointmentButton(
                      onPressed: () => context.push('/booking/select-stylist'),
                    ),
                    const SizedBox(height: 16),
                    AiRecommendationCard(
                      credits: user?.aiCredits ?? 0,
                      onTry: () => context.push('/ai-recommend'),
                    ),
                    const SizedBox(height: 24),
                    const HomeSectionHeader(
                      title: 'Upcoming Appointment',
                      dot: true,
                    ),
                    const SizedBox(height: 12),
                    UpcomingAppointmentCard(
                      appointment: nextAppointment,
                      onViewDetails: () => context.push('/bookings'),
                    ),
                    const SizedBox(height: 24),
                    HomeSectionHeader(
                      title: 'Popular Services',
                      action: 'See all',
                      onAction: () => context.push('/services'),
                    ),
                    const SizedBox(height: 12),
                    PopularServicesList(
                      services: liveServices,
                      onSelectService: (service) =>
                          context.push('/booking/select-slot', extra: service),
                      onAdd: () => context.push('/services'),
                    ),
                    const SizedBox(height: 24),
                    const HomeSectionHeader(
                      title: 'Special Offers',
                      action: 'Limited season',
                    ),
                    const SizedBox(height: 12),
                    SpecialOfferCard(
                      offer: featuredOffer,
                      onClaim: () => context.push('/customer/offers'),
                    ),
                    const SizedBox(height: 24),
                    const HomeSectionHeader(title: 'About SALON WOW'),
                    const SizedBox(height: 12),
                    AboutSalonCard(
                      onAction: (_) => context.push('/salon-details'),
                    ),
                  ],
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: _BottomNav(selected: _tab, onTap: (i) {
                    setState(() => _tab = i == 0 ? 0 : _tab);
                    _onTab(i);
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_CustomerHomeScreenState._tabs.length, (i) {
          final (icon, label) = _CustomerHomeScreenState._tabs[i];
          final isSelected = i == selected;
          return Expanded(
            child: GestureDetector(
              key: Key('nav_$label'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color:
                            isSelected ? AppColors.primary : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 22,
                        color:
                            isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}