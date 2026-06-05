import { PrismaClient } from '@prisma/client';
const prisma = new PrismaClient();

async function run() {
  await prisma.event.updateMany({
    where: { title: { contains: 'Tech Innovators' } },
    data: { 
      imageUrl: 'assets/images/concert/Tech Innovators.jpg', 
      bannerUrl: 'assets/images/concert/Tech Innovators.jpg' 
    }
  });
  console.log('Updated Tech Innovators image');
}

run().finally(() => prisma.$disconnect());
