import { Injectable, BadRequestException, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

export class CreateBookingDto {
  eventId: string;
  userName: string;
  userEmail: string;
  tierName: string;
  quantity: number;
}

@Injectable()
export class BookingsService {
  constructor(private prisma: PrismaService) {}

  async createBooking(dto: CreateBookingDto) {
    // 1. Find or create user
    let user = await this.prisma.user.findUnique({
      where: { email: dto.userEmail },
    });

    if (!user) {
      user = await this.prisma.user.create({
        data: {
          email: dto.userEmail,
          name: dto.userName,
          password: 'dummy-password', // Mock auth
        },
      });
    }

    // 2. Find event and ticket type
    const event = await this.prisma.event.findUnique({
      where: { id: dto.eventId },
      include: { ticketTypes: true },
    });

    if (!event) {
      throw new NotFoundException('Event not found');
    }

    let ticketType = event.ticketTypes.find(t => t.name === dto.tierName);
    if (!ticketType) {
      // If the flutter app sends a mock ticket type that doesn't exist, create it dynamically
      ticketType = await this.prisma.ticketType.create({
        data: {
          eventId: event.id,
          name: dto.tierName,
          price: event.price,
          capacity: 1000,
          available: 1000,
        }
      });
    }

    // 3. Check availability
    if (ticketType.available < dto.quantity) {
      throw new BadRequestException(`Only ${ticketType.available} seats remaining`);
    }

    // 4. Perform transaction
    const totalAmount = ticketType.price * dto.quantity;

    return this.prisma.$transaction(async (prisma) => {
      // Decrement available seats
      await prisma.ticketType.update({
        where: { id: ticketType.id },
        data: { available: ticketType.available - dto.quantity },
      });

      // Create booking
      const booking = await prisma.booking.create({
        data: {
          userId: user.id,
          eventId: event.id,
          ticketTypeId: ticketType.id,
          quantity: dto.quantity,
          totalAmount,
          status: 'CONFIRMED',
        },
      });

      return booking;
    });
  }

  async getUserBookings(userEmail: string) {
    const user = await this.prisma.user.findUnique({
      where: { email: userEmail },
    });

    if (!user) return [];

    return this.prisma.booking.findMany({
      where: { userId: user.id },
      include: {
        event: true,
        ticketType: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }
}
