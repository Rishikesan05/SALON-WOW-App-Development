import {
  AppointmentStatus,
  Gender,
  LoyaltyTier,
  NotificationType,
  OfferStatus,
  OfferTargetTier,
  PaymentType,
  PrismaClient,
  Role,
  ServiceCategory,
  SlotStatus,
  StylistStatus,
} from '@prisma/client';
import * as bcrypt from 'bcryptjs';
import * as dotenv from 'dotenv';
import * as path from 'path';

// Load environment variables from backend/.env or root .env
dotenv.config({ path: path.join(__dirname, '../backend/.env') });
dotenv.config({ path: path.join(__dirname, '../.env') });

const prisma = new PrismaClient({
  datasources: {
    db: {
      url: process.env.DIRECT_URL || process.env.DATABASE_URL,
    },
  },
});

// ─── Relative Date Helpers ───────────────────────────────────────────────────
const now = new Date();
const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());

function getRelativeDate(dayOffset: number): Date {
  const d = new Date(today);
  d.setDate(d.getDate() + dayOffset);
  return d;
}

function getRelativeDateTime(dayOffset: number, hours: number, minutes = 0): Date {
  const d = new Date(today);
  d.setDate(d.getDate() + dayOffset);
  d.setHours(hours, minutes, 0, 0);
  return d;
}

function getTimeOnly(hours: number, minutes = 0): Date {
  return new Date(Date.UTC(1970, 0, 1, hours, minutes, 0, 0));
}

async function main() {
  console.log('🌱 ======================================================================');
  console.log('🌱 Starting Idempotent 9-Table Production Seed for Salon WOW...');
  console.log(`🌱 Reference Date: ${today.toISOString().split('T')[0]}`);
  console.log('🌱 ======================================================================\n');

  const demoPasswordHash = await bcrypt.hash('Wow@12345', 10);

  // ─── 1. Idempotent Cleanup (child tables first) ─────────────────────────────
  console.log('🧹 Cleaning existing records for idempotent seed...');
  await prisma.notification.deleteMany();
  await prisma.appointment.deleteMany();
  await prisma.offer.deleteMany();
  await prisma.service.deleteMany();
  await prisma.timeSlot.deleteMany();
  await prisma.scheduleBlock.deleteMany();
  await prisma.stylist.deleteMany();
  await prisma.salonSettings.deleteMany();
  await prisma.user.deleteMany();

  // ─── 2. Users (Admin + Customers: +94XXXXXXXXX & @gmail.com only) ───────────
  console.log('👤 Seeding Users (Admin & Customers)...');

  const adminUser = await prisma.user.create({
    data: {
      full_name: 'Pubudu Harshana',
      phone: '+94771234567',
      email: 'admin.salonwow@gmail.com',
      password_hash: demoPasswordHash,
      role: Role.ADMIN,
      gender: Gender.MALE,
      city_location: 'Belihuloya',
      ai_credits: 2,
      loyalty_points: 0,
      loyalty_tier: LoyaltyTier.PLATINUM,
    },
  });

  const customerDilani = await prisma.user.create({
    data: {
      full_name: 'Dilani Perera',
      phone: '+94772345678',
      email: 'dilani.perera@gmail.com',
      password_hash: demoPasswordHash,
      profile_pic_url: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
      role: Role.CUSTOMER,
      gender: Gender.FEMALE,
      city_location: 'Belihuloya',
      ai_credits: 2,
      loyalty_points: 350,
      loyalty_tier: LoyaltyTier.GOLD,
    },
  });

  const customerSanduni = await prisma.user.create({
    data: {
      full_name: 'Sanduni Fernando',
      phone: '+94773456789',
      email: 'sanduni.fernando@gmail.com',
      password_hash: demoPasswordHash,
      profile_pic_url: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200',
      role: Role.CUSTOMER,
      gender: Gender.FEMALE,
      city_location: 'Pambahinna',
      ai_credits: 1,
      loyalty_points: 100,
      loyalty_tier: LoyaltyTier.SILVER,
    },
  });

  const customerKasun = await prisma.user.create({
    data: {
      full_name: 'Kasun Silva',
      phone: '+94715678901',
      email: 'kasun.silva@gmail.com',
      password_hash: demoPasswordHash,
      profile_pic_url: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
      role: Role.CUSTOMER,
      gender: Gender.MALE,
      city_location: 'Belihuloya',
      ai_credits: 2,
      loyalty_points: 220,
      loyalty_tier: LoyaltyTier.SILVER,
    },
  });

  const customerRishikesan = await prisma.user.create({
    data: {
      full_name: 'S. Rishikesan',
      phone: '+94761122334',
      email: 'rishikesan.wow@gmail.com',
      password_hash: demoPasswordHash,
      role: Role.CUSTOMER,
      gender: Gender.MALE,
      city_location: 'Balangoda',
      ai_credits: 2,
      loyalty_points: 600,
      loyalty_tier: LoyaltyTier.GOLD,
    },
  });

  // ─── 3. Salon Settings (Info + Working Hours + Google Maps Rating) ──────────
  console.log('💈 Seeding Salon Settings & Default Operating Hours...');

  const salonSettings = await prisma.salonSettings.create({
    data: {
      name: 'Salon WOW',
      phone: '+94771234567',
      address: 'Pambahinna Junction, Belihuloya, Ratnapura, Sri Lanka',
      city: 'Belihuloya',
      latitude: 6.7145,
      longitude: 80.7852,
      established_year: 2019,
      currency: 'LKR',
      opens_at: getTimeOnly(9, 0),
      closes_at: getTimeOnly(19, 0),
      google_rating: 4.9,
      google_review_count: 184,
    },
  });

  // ─── 4. Stylists (1 Male + 1 Female Floor Concurrency Model) ───────────────
  console.log('✂️  Seeding Stylists (1 Male + 1 Female)...');

  const maleStylist = await prisma.stylist.create({
    data: {
      name: 'Mr. Pubudu',
      gender: Gender.MALE,
      title: "Master Barber & Men's Grooming Specialist",
      specialization: 'Precision Haircuts, Beard Sculpting, Keratin & Kids Cuts',
      experience_years: 11,
      status: StylistStatus.ACTIVE,
    },
  });

  const femaleStylist = await prisma.stylist.create({
    data: {
      name: 'Mrs. Pubudu',
      gender: Gender.FEMALE,
      title: 'Master Hair Stylist & Bridal Specialist',
      specialization: 'Bridal Dressing, Hair Coloring, Herbal Facials & Hair Spa',
      experience_years: 9,
      status: StylistStatus.ACTIVE,
    },
  });

  // ─── 5. Schedule Blocks (Admin Closures & Stylist Leaves) ───────────────────
  console.log('🚫 Seeding Schedule Blocks...');

  await prisma.scheduleBlock.createMany({
    data: [
      {
        salon_id: salonSettings.salon_id,
        stylist_id: null,
        title: 'Poya Day Holiday',
        reason: 'Salon closed for full moon Poya Day observance.',
        start_time: getRelativeDateTime(10, 0, 0),
        end_time: getRelativeDateTime(10, 23, 59),
        is_full_day: true,
      },
      {
        salon_id: salonSettings.salon_id,
        stylist_id: null,
        title: 'Equipment Maintenance',
        reason: 'Scheduled electrical & steamer servicing from 1:00 PM to 2:00 PM.',
        start_time: getRelativeDateTime(5, 13, 0),
        end_time: getRelativeDateTime(5, 14, 0),
        is_full_day: false,
      },
      {
        salon_id: salonSettings.salon_id,
        stylist_id: femaleStylist.stylist_id,
        title: 'Personal Leave',
        reason: 'Mrs. Pubudu unavailable on morning session.',
        start_time: getRelativeDateTime(3, 9, 0),
        end_time: getRelativeDateTime(3, 13, 0),
        is_full_day: false,
      },
    ],
  });

  // ─── 6. Time Slots (Day +1 & Day +2 for both Stylists) ─────────────────────
  console.log('⏰ Seeding Time Slots...');

  const slotHours = [9, 10, 11, 14, 15, 16, 17];
  const timeSlotsData: Array<{
    stylist_id: string;
    date: Date;
    start_time: Date;
    end_time: Date;
    status: SlotStatus;
  }> = [];

  for (const dayOffset of [1, 2]) {
    const slotDate = getRelativeDate(dayOffset);
    for (const hour of slotHours) {
      // Tomorrow 10:00 AM is booked for both Male and Female stylists (gender concurrency demo)
      const isTomorrowTen = dayOffset === 1 && hour === 10;
      const isTomorrowElevenFemale = dayOffset === 1 && hour === 11;

      timeSlotsData.push({
        stylist_id: maleStylist.stylist_id,
        date: slotDate,
        start_time: getRelativeDateTime(dayOffset, hour, 0),
        end_time: getRelativeDateTime(dayOffset, hour + 1, 0),
        status: isTomorrowTen ? SlotStatus.BOOKED : SlotStatus.AVAILABLE,
      });

      timeSlotsData.push({
        stylist_id: femaleStylist.stylist_id,
        date: slotDate,
        start_time: getRelativeDateTime(dayOffset, hour, 0),
        end_time: getRelativeDateTime(dayOffset, hour + 1, 0),
        status: isTomorrowTen || isTomorrowElevenFemale ? SlotStatus.BOOKED : SlotStatus.AVAILABLE,
      });
    }
  }

  await prisma.timeSlot.createMany({ data: timeSlotsData });

  // ─── 7. Services (Category Tabs: MEN, WOMEN, KIDS, UNISEX + Stylist) ──────
  console.log('💆 Seeding Services...');

  const mensHaircut = await prisma.service.create({
    data: {
      stylist_id: maleStylist.stylist_id,
      category: ServiceCategory.MEN,
      name: 'Signature Men Haircut',
      description: 'Precision scissor & clipper cut with wash and styling.',
      price: 1200.0,
      duration_minutes: 30,
      points_reward: 50,
      is_active: true,
    },
  });

  const beardSculpt = await prisma.service.create({
    data: {
      stylist_id: maleStylist.stylist_id,
      category: ServiceCategory.MEN,
      name: 'Hot Towel Beard Sculpting',
      description: 'Detailed razor trim with soothing hot towel finish.',
      price: 800.0,
      duration_minutes: 30,
      points_reward: 30,
      is_active: true,
    },
  });

  const womensHaircut = await prisma.service.create({
    data: {
      stylist_id: femaleStylist.stylist_id,
      category: ServiceCategory.WOMEN,
      name: 'Women Layer Cut & Blow Dry',
      description: 'Custom feather or layer cut with volume blow dry.',
      price: 2500.0,
      duration_minutes: 60,
      points_reward: 100,
      is_active: true,
    },
  });

  const hairColoring = await prisma.service.create({
    data: {
      stylist_id: femaleStylist.stylist_id,
      category: ServiceCategory.WOMEN,
      name: 'Global Hair Coloring',
      description: 'Ammonia-free rich hair color treatment with gloss mask.',
      price: 6500.0,
      duration_minutes: 120,
      points_reward: 200,
      is_active: true,
    },
  });

  const kidsHaircut = await prisma.service.create({
    data: {
      stylist_id: maleStylist.stylist_id,
      category: ServiceCategory.KIDS,
      name: 'Kids Gentle Haircut',
      description: 'Comfortable and neat styling for children under 12.',
      price: 900.0,
      duration_minutes: 30,
      points_reward: 40,
      is_active: true,
    },
  });

  const botanicalSpa = await prisma.service.create({
    data: {
      stylist_id: femaleStylist.stylist_id,
      category: ServiceCategory.UNISEX,
      name: 'Botanical Scalp & Hair Spa',
      description: 'Deep nourishing herbal mask and relaxing scalp massage.',
      price: 3500.0,
      duration_minutes: 60,
      points_reward: 120,
      is_active: true,
    },
  });

  // ─── 8. Offers (Full Cash OR Full WOW Points + Assigned Stylist) ───────────
  console.log('🏷️  Seeding Offers...');

  const groomPackageOffer = await prisma.offer.create({
    data: {
      stylist_id: maleStylist.stylist_id,
      title: 'Executive Groom Combo',
      description: 'Signature Men Haircut + Hot Towel Beard Sculpting + Hair Wash.',
      cash_price: 1800.0,
      points_cost: 200,
      valid_until: getRelativeDate(45),
      target_tier: OfferTargetTier.ALL,
      status: OfferStatus.ACTIVE,
    },
  });

  const bridalGlowOffer = await prisma.offer.create({
    data: {
      stylist_id: femaleStylist.stylist_id,
      title: 'Gold Glow Spa Package',
      description: 'Women Layer Cut & Blow Dry + Botanical Scalp & Hair Spa.',
      cash_price: 4800.0,
      points_cost: 450,
      valid_until: getRelativeDate(30),
      target_tier: OfferTargetTier.GOLD,
      status: OfferStatus.ACTIVE,
    },
  });

  await prisma.offer.create({
    data: {
      stylist_id: femaleStylist.stylist_id,
      title: 'Monsoon Herbal Refresh',
      description: 'Seasonal deep hydration ritual (Expired demo offer).',
      cash_price: 2800.0,
      points_cost: 300,
      valid_until: getRelativeDate(-10),
      target_tier: OfferTargetTier.ALL,
      status: OfferStatus.EXPIRED,
    },
  });

  // ─── 9. Appointments (Single ID, 1-Boy + 1-Girl Concurrency, Cash/Points) ─
  console.log('📅 Seeding Appointments...');

  // 1) Tomorrow 10:00 AM — Male customer with Male stylist (CONFIRMED, CASH)
  await prisma.appointment.create({
    data: {
      appointment_id: 'WOW-84920',
      customer_id: customerKasun.user_id,
      customer_gender: Gender.MALE,
      stylist_id: maleStylist.stylist_id,
      service_id: mensHaircut.service_id,
      booking_date: getRelativeDate(1),
      start_time: getRelativeDateTime(1, 10, 0),
      end_time: getRelativeDateTime(1, 10, 30),
      status: AppointmentStatus.CONFIRMED,
      total_amount: 1200.0,
      payment_type: PaymentType.CASH,
      points_to_award: mensHaircut.points_reward,
    },
  });

  // 2) Tomorrow 10:00 AM — Female customer with Female stylist AT THE SAME TIME (CONFIRMED, CASH)
  await prisma.appointment.create({
    data: {
      appointment_id: 'WOW-84921',
      customer_id: customerDilani.user_id,
      customer_gender: Gender.FEMALE,
      stylist_id: femaleStylist.stylist_id,
      service_id: womensHaircut.service_id,
      booking_date: getRelativeDate(1),
      start_time: getRelativeDateTime(1, 10, 0),
      end_time: getRelativeDateTime(1, 11, 0),
      status: AppointmentStatus.CONFIRMED,
      total_amount: 2500.0,
      payment_type: PaymentType.CASH,
      points_to_award: womensHaircut.points_reward,
    },
  });

  // 3) Tomorrow 11:00 AM — Female customer pending approval (PENDING, CASH)
  await prisma.appointment.create({
    data: {
      appointment_id: 'WOW-84922',
      customer_id: customerSanduni.user_id,
      customer_gender: Gender.FEMALE,
      stylist_id: femaleStylist.stylist_id,
      service_id: hairColoring.service_id,
      booking_date: getRelativeDate(1),
      start_time: getRelativeDateTime(1, 11, 0),
      end_time: getRelativeDateTime(1, 13, 0),
      status: AppointmentStatus.PENDING,
      total_amount: 6500.0,
      payment_type: PaymentType.CASH,
      points_to_award: hairColoring.points_reward,
    },
  });

  // 4) +2 Days 14:00 PM — Offer redeemed fully using WOW_POINTS (CONFIRMED, 0.00 cash)
  await prisma.appointment.create({
    data: {
      appointment_id: 'WOW-84923',
      customer_id: customerRishikesan.user_id,
      customer_gender: Gender.MALE,
      stylist_id: maleStylist.stylist_id,
      offer_id: groomPackageOffer.offer_id,
      booking_date: getRelativeDate(2),
      start_time: getRelativeDateTime(2, 14, 0),
      end_time: getRelativeDateTime(2, 15, 0),
      status: AppointmentStatus.CONFIRMED,
      total_amount: 0.0,
      payment_type: PaymentType.WOW_POINTS,
      points_to_award: 0,
    },
  });

  // 5) Yesterday (-1 Day) — Completed appointment where points were awarded (COMPLETED, CASH)
  await prisma.appointment.create({
    data: {
      appointment_id: 'WOW-84918',
      customer_id: customerDilani.user_id,
      customer_gender: Gender.FEMALE,
      stylist_id: femaleStylist.stylist_id,
      service_id: botanicalSpa.service_id,
      booking_date: getRelativeDate(-1),
      start_time: getRelativeDateTime(-1, 15, 0),
      end_time: getRelativeDateTime(-1, 16, 0),
      status: AppointmentStatus.COMPLETED,
      total_amount: 3500.0,
      payment_type: PaymentType.CASH,
      points_to_award: botanicalSpa.points_reward,
    },
  });

  // 6) +3 Days 09:30 AM — Rejected booking (overlap with Mrs. Pubudu's leave block)
  await prisma.appointment.create({
    data: {
      appointment_id: 'WOW-84924',
      customer_id: customerSanduni.user_id,
      customer_gender: Gender.FEMALE,
      stylist_id: femaleStylist.stylist_id,
      service_id: womensHaircut.service_id,
      booking_date: getRelativeDate(3),
      start_time: getRelativeDateTime(3, 9, 30),
      end_time: getRelativeDateTime(3, 10, 30),
      status: AppointmentStatus.REJECTED,
      total_amount: 2500.0,
      payment_type: PaymentType.CASH,
      points_to_award: 0,
    },
  });

  // Unused variables kept clean for future references
  void adminUser;
  void beardSculpt;
  void kidsHaircut;
  void bridalGlowOffer;

  // ─── 10. Notifications ──────────────────────────────────────────────────────
  console.log('🔔 Seeding Notifications...');

  await prisma.notification.createMany({
    data: [
      {
        user_id: customerDilani.user_id,
        title: 'Booking Confirmed!',
        message: 'Appointment WOW-84921 tomorrow at 10:00 AM with Mrs. Pubudu is confirmed.',
        type: NotificationType.BOOKING,
        is_read: false,
      },
      {
        user_id: customerDilani.user_id,
        title: '+120 WOW Points Earned!',
        message: 'You earned 120 WOW Points for completing Botanical Scalp & Hair Spa (WOW-84918).',
        type: NotificationType.POINTS,
        is_read: true,
      },
      {
        user_id: customerKasun.user_id,
        title: 'Booking Confirmed!',
        message: 'Appointment WOW-84920 tomorrow at 10:00 AM with Mr. Pubudu is confirmed.',
        type: NotificationType.BOOKING,
        is_read: false,
      },
      {
        user_id: customerRishikesan.user_id,
        title: 'Gold Glow Spa Package Unlocked',
        message: 'Use 450 WOW Points or LKR 4,800 cash to book our Gold Glow Spa Package!',
        type: NotificationType.OFFER,
        is_read: false,
      },
    ],
  });

  console.log('\n🎉 ALL 9 PRODUCTION TABLES SEEDED SUCCESSFULLY FOR SALON WOW!');
}

main()
  .catch((e) => {
    console.error('❌ Seed failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
