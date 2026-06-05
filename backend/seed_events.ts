import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  const mockEvents = [
    {
      title: "Coldplay: Eco-Spheres Tour",
      category: "Music",
      description: "Coldplay's eco-friendly world tour. A massive spectacle.",
      imageUrl: "https://images.unsplash.com/photo-1470229722913-7c092bceade4?w=800",
      bannerUrl: "https://images.unsplash.com/photo-1470229722913-7c092bceade4?w=800",
      location: "Mumbai, India",
      date: new Date("2026-11-15T18:00:00.000Z"),
      price: 5000,
      status: "PUBLISHED",
    },
    {
      title: "Tech Innovators Summit '26",
      category: "Tech",
      description: "The biggest tech conference in Asia. Explore future tech.",
      imageUrl: "https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800",
      bannerUrl: "https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800",
      location: "Bengaluru, India",
      date: new Date("2026-09-10T09:00:00.000Z"),
      price: 1500,
      status: "PUBLISHED",
    },
    {
      title: "StandUp Showcase: Zakir Khan",
      category: "Comedy",
      description: "Zakir Khan live comedy special. Prepare for endless laughs.",
      imageUrl: "https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=800",
      bannerUrl: "https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=800",
      location: "Delhi, India",
      date: new Date("2026-08-05T20:00:00.000Z"),
      price: 999,
      status: "PUBLISHED",
    },
    {
      title: "El Clásico Screening",
      category: "Sports",
      description: "Live screening of Real Madrid vs Barcelona with fans.",
      imageUrl: "https://images.unsplash.com/photo-1518605368461-1e1e24785b7c?w=800",
      bannerUrl: "https://images.unsplash.com/photo-1518605368461-1e1e24785b7c?w=800",
      location: "Pune, India",
      date: new Date("2026-10-25T00:30:00.000Z"),
      price: 500,
      status: "PUBLISHED",
    }
  ];

  for (const event of mockEvents) {
    const createdEvent = await prisma.event.create({
      data: event as any,
    });
    console.log(`Created event: \${createdEvent.title}`);
    
    // Create dummy ticket type for the event
    await prisma.ticketType.create({
      data: {
        eventId: createdEvent.id,
        name: "General Admission",
        price: event.price,
        capacity: 500,
        available: 500,
      }
    });
    console.log(`Created tickets for: \${createdEvent.title}`);
  }
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
