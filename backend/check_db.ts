import { PrismaClient } from '@prisma/client';
const prisma = new PrismaClient();

async function check() {
  const tts = await prisma.ticketType.findMany();
  console.log('TicketTypes count:', tts.length);
  if (tts.length > 0) {
    console.log(tts[0]);
  }
}

check().finally(() => prisma.$disconnect());
