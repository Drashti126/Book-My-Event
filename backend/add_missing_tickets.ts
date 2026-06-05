import { PrismaClient } from '@prisma/client';
const prisma = new PrismaClient();

async function addMissingTickets() {
  const events = await prisma.event.findMany({ include: { ticketTypes: true } });
  for (const ev of events) {
    if (ev.ticketTypes.length === 0) {
      await prisma.ticketType.create({
        data: {
          eventId: ev.id,
          name: "General Admission",
          price: ev.price || 500,
          capacity: 500,
          available: 500,
        }
      });
      console.log(`Added tickets for: ${ev.title}`);
    }
  }
}

addMissingTickets().finally(() => prisma.$disconnect());
