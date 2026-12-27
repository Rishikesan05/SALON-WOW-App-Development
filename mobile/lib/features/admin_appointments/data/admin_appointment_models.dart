/// Appointment lifecycle statuses matching Prisma `AppointmentStatus`.
enum AdminAppointmentStatus {
  pending('PENDING', 'Pending'),
  confirmed('CONFIRMED', 'Confirmed'),
  completed('COMPLETED', 'Completed'),
  rejected('REJECTED', 'Rejected');

  final String apiValue;
  final String label;

  const AdminAppointmentStatus(this.apiValue, this.label);

  static AdminAppointmentStatus fromApiValue(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in AdminAppointmentStatus.values) {
      if (value.apiValue == normalized) return value;
    }
    return AdminAppointmentStatus.pending;
  }
}

/// Gender filter values matching Prisma `Gender`.
enum AdminGender {
  male('MALE', 'Male'),
  female('FEMALE', 'Female');

  final String apiValue;
  final String label;

  const AdminGender(this.apiValue, this.label);

  static AdminGender fromApiValue(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in AdminGender.values) {
      if (value.apiValue == normalized) return value;
    }
    return AdminGender.female;
  }
}

/// Payment type matching Prisma `PaymentType`.
enum AdminPaymentType {
  cash('CASH', 'Pay at Salon'),
  wowPoints('WOW_POINTS', 'WOW Points');

  final String apiValue;
  final String label;

  const AdminPaymentType(this.apiValue, this.label);

  static AdminPaymentType fromApiValue(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in AdminPaymentType.values) {
      if (value.apiValue == normalized) return value;
    }
    return AdminPaymentType.cash;
  }
}

class AdminAppointmentCustomer {
  final String userId;
  final String fullName;
  final String phone;
  final String email;
  final String loyaltyTier;

  const AdminAppointmentCustomer({
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.loyaltyTier,
  });

  factory AdminAppointmentCustomer.fromJson(Map<String, dynamic> json) {
    return AdminAppointmentCustomer(
      userId: '${json['user_id'] ?? ''}',
      fullName: '${json['full_name'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      email: '${json['email'] ?? ''}',
      loyaltyTier: '${json['loyalty_tier'] ?? ''}',
    );
  }
}

class AdminAppointmentStylist {
  final String stylistId;
  final String name;
  final String gender;
  final String title;

  const AdminAppointmentStylist({
    required this.stylistId,
    required this.name,
    required this.gender,
    required this.title,
  });

  factory AdminAppointmentStylist.fromJson(Map<String, dynamic> json) {
    return AdminAppointmentStylist(
      stylistId: '${json['stylist_id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      gender: '${json['gender'] ?? ''}',
      title: '${json['title'] ?? ''}',
    );
  }
}

class AdminAppointmentService {
  final String serviceId;
  final String name;
  final String category;

  const AdminAppointmentService({
    required this.serviceId,
    required this.name,
    required this.category,
  });

  factory AdminAppointmentService.fromJson(Map<String, dynamic> json) {
    return AdminAppointmentService(
      serviceId: '${json['service_id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      category: '${json['category'] ?? ''}',
    );
  }
}

class AdminAppointmentOffer {
  final String offerId;
  final String title;

  const AdminAppointmentOffer({
    required this.offerId,
    required this.title,
  });

  factory AdminAppointmentOffer.fromJson(Map<String, dynamic> json) {
    return AdminAppointmentOffer(
      offerId: '${json['offer_id'] ?? ''}',
      title: '${json['title'] ?? ''}',
    );
  }
}

/// Full appointment record returned by admin `GET /appointments` endpoints.
class AdminAppointment {
  final String appointmentId;
  final String customerId;
  final AdminGender customerGender;
  final String stylistId;
  final String? serviceId;
  final String? offerId;
  final DateTime bookingDate;
  final DateTime startTime;
  final DateTime endTime;
  final AdminAppointmentStatus status;
  final double totalAmount;
  final AdminPaymentType paymentType;
  final int pointsToAward;
  final DateTime? createdAt;
  final AdminAppointmentCustomer? customer;
  final AdminAppointmentStylist? stylist;
  final AdminAppointmentService? service;
  final AdminAppointmentOffer? offer;

  const AdminAppointment({
    required this.appointmentId,
    required this.customerId,
    required this.customerGender,
    required this.stylistId,
    this.serviceId,
    this.offerId,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.totalAmount,
    this.paymentType = AdminPaymentType.cash,
    this.pointsToAward = 0,
    this.createdAt,
    this.customer,
    this.stylist,
    this.service,
    this.offer,
  });

  factory AdminAppointment.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value, {DateTime? fallback}) {
      if (value is String) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed.toLocal();
      }
      return fallback ?? DateTime.now();
    }

    final rawCustomer = json['customer'];
    final rawStylist = json['stylist'];
    final rawService = json['service'];
    final rawOffer = json['offer'];

    return AdminAppointment(
      appointmentId: '${json['appointment_id'] ?? ''}',
      customerId: '${json['customer_id'] ?? ''}',
      customerGender: AdminGender.fromApiValue(json['customer_gender'] as String?),
      stylistId: '${json['stylist_id'] ?? ''}',
      serviceId: json['service_id'] is String ? json['service_id'] as String : null,
      offerId: json['offer_id'] is String ? json['offer_id'] as String : null,
      bookingDate: parseDate(json['booking_date']),
      startTime: parseDate(json['start_time']),
      endTime: parseDate(json['end_time']),
      status: AdminAppointmentStatus.fromApiValue(json['status'] as String?),
      totalAmount: _parseDouble(json['total_amount']),
      paymentType: AdminPaymentType.fromApiValue(json['payment_type'] as String?),
      pointsToAward: _parseInt(json['points_to_award']),
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)?.toLocal()
          : null,
      customer: rawCustomer is Map
          ? AdminAppointmentCustomer.fromJson(
              Map<String, dynamic>.from(rawCustomer),
            )
          : null,
      stylist: rawStylist is Map
          ? AdminAppointmentStylist.fromJson(
              Map<String, dynamic>.from(rawStylist),
            )
          : null,
      service: rawService is Map
          ? AdminAppointmentService.fromJson(
              Map<String, dynamic>.from(rawService),
            )
          : null,
      offer: rawOffer is Map
          ? AdminAppointmentOffer.fromJson(
              Map<String, dynamic>.from(rawOffer),
            )
          : null,
    );
  }

  /// Display title: service name, offer title, or appointment reference.
  String get itemTitle {
    if (service != null && service!.name.trim().isNotEmpty) {
      return service!.name;
    }
    if (offer != null && offer!.title.trim().isNotEmpty) {
      return offer!.title;
    }
    return 'Appointment $appointmentId';
  }

  String get customerName {
    final name = customer?.fullName.trim();
    if (name != null && name.isNotEmpty) return name;
    return 'Customer';
  }
}

class AdminAppointmentsMeta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const AdminAppointmentsMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory AdminAppointmentsMeta.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const AdminAppointmentsMeta(
        total: 0,
        page: 1,
        limit: 20,
        totalPages: 0,
      );
    }
    return AdminAppointmentsMeta(
      total: _parseInt(json['total']),
      page: _parseInt(json['page']),
      limit: _parseInt(json['limit']),
      totalPages: _parseInt(json['totalPages']),
    );
  }
}

class AdminAppointmentsPage {
  final List<AdminAppointment> items;
  final AdminAppointmentsMeta meta;

  const AdminAppointmentsPage({
    required this.items,
    required this.meta,
  });

  factory AdminAppointmentsPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final rawMeta = json['meta'];

    return AdminAppointmentsPage(
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => AdminAppointment.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : const [],
      meta: AdminAppointmentsMeta.fromJson(
        rawMeta is Map ? Map<String, dynamic>.from(rawMeta) : null,
      ),
    );
  }
}

/// Summary returned by `GET /appointments/dashboard`.
class AdminDashboardSummary {
  final String date;
  final int todayAppointments;
  final int pendingRequests;
  final int completedAppointments;
  final double totalCashRevenueLkr;
  final int totalCustomers;
  final int activeStylists;

  const AdminDashboardSummary({
    required this.date,
    required this.todayAppointments,
    required this.pendingRequests,
    required this.completedAppointments,
    required this.totalCashRevenueLkr,
    required this.totalCustomers,
    required this.activeStylists,
  });

  factory AdminDashboardSummary.fromJson(Map<String, dynamic> json) {
    return AdminDashboardSummary(
      date: '${json['date'] ?? ''}',
      todayAppointments: _parseInt(json['today_appointments']),
      pendingRequests: _parseInt(json['pending_requests']),
      completedAppointments: _parseInt(json['completed_appointments']),
      totalCashRevenueLkr: _parseDouble(json['total_cash_revenue_lkr']),
      totalCustomers: _parseInt(json['total_customers']),
      activeStylists: _parseInt(json['active_stylists']),
    );
  }
}

/// Query parameters matching backend `AppointmentsQueryDto`.
class AdminAppointmentsQuery {
  final AdminAppointmentStatus? status;
  final String? bookingDate; // YYYY-MM-DD
  final String? stylistId;
  final AdminGender? customerGender;
  final int page;
  final int limit;

  const AdminAppointmentsQuery({
    this.status,
    this.bookingDate,
    this.stylistId,
    this.customerGender,
    this.page = 1,
    this.limit = 20,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (status != null) params['status'] = status!.apiValue;
    if (bookingDate != null && bookingDate!.trim().isNotEmpty) {
      params['booking_date'] = bookingDate!.trim();
    }
    if (stylistId != null && stylistId!.trim().isNotEmpty) {
      params['stylist_id'] = stylistId!.trim();
    }
    if (customerGender != null) {
      params['customer_gender'] = customerGender!.apiValue;
    }
    return params;
  }

  AdminAppointmentsQuery copyWith({
    AdminAppointmentStatus? status,
    bool clearStatus = false,
    String? bookingDate,
    bool clearBookingDate = false,
    String? stylistId,
    bool clearStylistId = false,
    AdminGender? customerGender,
    bool clearGender = false,
    int? page,
    int? limit,
  }) {
    return AdminAppointmentsQuery(
      status: clearStatus ? null : (status ?? this.status),
      bookingDate: clearBookingDate ? null : (bookingDate ?? this.bookingDate),
      stylistId: clearStylistId ? null : (stylistId ?? this.stylistId),
      customerGender: clearGender ? null : (customerGender ?? this.customerGender),
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AdminAppointmentsQuery &&
            other.status == status &&
            other.bookingDate == bookingDate &&
            other.stylistId == stylistId &&
            other.customerGender == customerGender &&
            other.page == page &&
            other.limit == limit);
  }

  @override
  int get hashCode => Object.hash(
        status,
        bookingDate,
        stylistId,
        customerGender,
        page,
        limit,
      );
}

enum AdminAppointmentsFailureType {
  notFound,
  validation,
  conflict,
  network,
  invalidResponse,
  unknown,
}

class AdminAppointmentsException implements Exception {
  final AdminAppointmentsFailureType type;
  final String message;

  const AdminAppointmentsException(this.type, this.message);

  @override
  String toString() => 'AdminAppointmentsException($type): $message';
}

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? 0.0;
  return 0.0;
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}