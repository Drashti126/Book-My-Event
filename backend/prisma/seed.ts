import 'dotenv/config';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('Seeding database with events...');

  const event1 = await prisma.event.create({
    data: {
      title: 'Arijit Singh Live Concert',
      date: new Date('2026-07-15T18:00:00Z'),
      location: 'Jio World Garden, Mumbai',
      imageUrl: 'https://images.unsplash.com/photo-1540039155732-68473682dc10?w=800',
      price: 2500,
      category: 'Music',
      description: 'Experience the magic of Arijit Singh live in Mumbai. An evening full of soulful melodies and unforgettable memories.',
    },
  });

  const event2 = await prisma.event.create({
    data: {
      title: 'Google I/O Extended',
      date: new Date('2026-08-05T09:00:00Z'),
      location: 'Bangalore International Centre',
      imageUrl: 'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=800',
      price: 500,
      category: 'Tech',
      description: 'Join developers and tech enthusiasts to discuss the latest Google technologies and innovations.',
    },
  });

  const event3 = await prisma.event.create({
    data: {
      title: 'Zakir Khan Standup',
      date: new Date('2026-07-22T20:00:00Z'),
      location: 'Siri Fort Auditorium, Delhi',
      imageUrl: 'https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=800',
      price: 1500,
      category: 'Comedy',
      description: 'Get ready for an evening full of laughter with the one and only Sakht Launda.',
    },
  });

  console.log('Seed successful! Added events:', [event1.title, event2.title, event3.title]);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
