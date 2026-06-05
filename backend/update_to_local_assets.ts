import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  const events = await prisma.event.findMany();
  
  for (const event of events) {
    let url = 'assets/images/sponsors/tech.webp';
    if (event.title.includes('Arijit')) url = 'assets/images/concert/Arjit singh.jpg';
    if (event.title.includes('Google')) url = 'assets/images/concert/Google.jpg';
    if (event.title.includes('Coldplay')) url = 'assets/images/concert/coldplay.jpg';
    if (event.title.includes('StandUp') || event.title.includes('Zakir')) url = 'assets/images/concert/comady.jpg';
    if (event.title.includes('Clásico') || event.title.includes('Clasico')) url = 'assets/images/concert/sports.jpg';

    await prisma.event.update({
      where: { id: event.id },
      data: {
        imageUrl: url,
        bannerUrl: url,
      },
    });
    console.log(`Updated event ${event.title} with local asset ${url}`);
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
