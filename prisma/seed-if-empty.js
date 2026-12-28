const { execSync } = require('child_process');
const path = require('path');

// Resolve PrismaClient from backend/node_modules or root node_modules
let PrismaClient;
try {
  ({ PrismaClient } = require(path.resolve(__dirname, '../backend/node_modules/@prisma/client')));
} catch {
  ({ PrismaClient } = require('@prisma/client'));
}

async function main() {
  const prisma = new PrismaClient();
  try {
    const userCount = await prisma.user.count();
    if (userCount > 0) {
      console.log(`[seed-if-empty] Database already seeded (${userCount} users found). Skipping seed.`);
      return;
    }

    console.log('[seed-if-empty] Empty database detected (0 users). Running initial production seed...');
    execSync('npx tsx ../prisma/seed.ts', {
      cwd: path.resolve(__dirname, '../backend'),
      stdio: 'inherit',
      env: process.env,
    });
    console.log('[seed-if-empty] Initial seed completed successfully.');
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((err) => {
  console.error('[seed-if-empty] Failed:', err);
  process.exit(1);
});
