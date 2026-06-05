import { PrismaClient } from '@prisma/client';
const prisma = new PrismaClient();

async function updateTickets() {
  // Delete all bookings first
  await prisma.booking.deleteMany({});

  // Then delete all ticket types
  await prisma.ticketType.deleteMany({});
  
  const events = await prisma.event.findMany();
  for (const ev of events) {
    const basePrice = ev.price || 500;
    
    // Standard Pass
    await prisma.ticketType.create({
      data: {
        eventId: ev.id,
        name: "Standard Pass",
        price: basePrice,
        capacity: 300,
        available: 300,
      }
    });

    // VIP Pass
    await prisma.ticketType.create({
      data: {
        eventId: ev.id,
        name: "VIP Pass",
        price: Math.round(basePrice * 1.5), // e.g. 500 -> 750
        capacity: 100,
        available: 100,
      }
    });
    
    console.log(`Updated tickets for: ${ev.title} (Standard: ₹${basePrice}, VIP: ₹${Math.round(basePrice * 1.5)})`);
  }
}

updateTickets().finally(() => prisma.$disconnect());
