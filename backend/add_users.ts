import { PrismaClient } from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function addUsers() {
  const adminEmail = 'admin@bookmyevent.com';
  const userEmail = 'user@bookmyevent.com';
  
  const defaultPassword = 'password123';
  const hashedPassword = await bcrypt.hash(defaultPassword, 10);

  // Add Admin
  await prisma.user.upsert({
    where: { email: adminEmail },
    update: { password: hashedPassword },
    create: {
      email: adminEmail,
      name: 'System Admin',
      password: hashedPassword,
      role: 'ADMIN',
    },
  });
  console.log(`Ensured admin user: ${adminEmail} / ${defaultPassword}`);

  // Add User
  await prisma.user.upsert({
    where: { email: userEmail },
    update: { password: hashedPassword },
    create: {
      email: userEmail,
      name: 'Regular User',
      password: hashedPassword,
      role: 'USER',
    },
  });
  console.log(`Ensured regular user: ${userEmail} / ${defaultPassword}`);
}

addUsers().catch(console.error).finally(() => prisma.$disconnect());
