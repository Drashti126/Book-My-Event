import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  const events = await prisma.event.findMany();
  let counter = 1;
  for (const event of events) {
    const randomSeed = Math.floor(Math.random() * 1000);
    // Use a reliable placeholder service with a different seed for each to get unique images
    const url = `https://picsum.photos/seed/${randomSeed}/800/600`;
    
    await prisma.event.update({
      where: { id: event.id },
      data: {
        imageUrl: url,
        bannerUrl: url,
      },
    });
    console.log(`Updated event ${event.title} with image ${url}`);
    counter++;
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
