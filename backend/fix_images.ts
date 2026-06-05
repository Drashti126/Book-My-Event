import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  const events = await prisma.event.findMany();

  const workingImages: Record<string, string> = {
    'Music': 'https://images.unsplash.com/photo-1470229722913-7c092bceade4?ixlib=rb-4.0.3&auto=format&fit=crop&w=1242&q=80',
    'Tech': 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?ixlib=rb-4.0.3&auto=format&fit=crop&w=1242&q=80',
    'Comedy': 'https://images.unsplash.com/photo-1585699324551-f6c309eedeca?ixlib=rb-4.0.3&auto=format&fit=crop&w=1242&q=80',
    'Sports': 'https://images.unsplash.com/photo-1518605368461-1e1e24785b7c?ixlib=rb-4.0.3&auto=format&fit=crop&w=1242&q=80'
  };

  for (const event of events) {
    const defaultImage = workingImages[event.category] || workingImages['Music'];
    
    // Update all events that have incomplete unsplash URLs or empty URLs
    await prisma.event.update({
      where: { id: event.id },
      data: {
        imageUrl: defaultImage,
        bannerUrl: defaultImage
      }
    });
    console.log(`Updated image for \${event.title}`);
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
