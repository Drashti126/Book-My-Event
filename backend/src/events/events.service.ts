import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { Event, Prisma } from '@prisma/client';

@Injectable()
export class EventsService {
  constructor(private prisma: PrismaService) {}

  async findAll(): Promise<Event[]> {
    return this.prisma.event.findMany({
      orderBy: { date: 'asc' },
      include: { ticketTypes: true, sponsors: true },
    });
  }

  async create(data: Prisma.EventCreateInput): Promise<Event> {
    return this.prisma.event.create({
      data,
    });
  }

  async findOne(id: string) {
    return this.prisma.event.findUnique({
      where: { id },
      include: { ticketTypes: true, sponsors: true },
    });
  }

  async update(id: string, data: Prisma.EventUpdateInput) {
    return this.prisma.event.update({
      where: { id },
      data,
    });
  }

  async remove(id: string) {
    return this.prisma.event.delete({
      where: { id },
    });
  }

  async addTicketType(eventId: string, data: Omit<Prisma.TicketTypeCreateInput, 'event'>) {
    return this.prisma.ticketType.create({
      data: {
        ...data,
        event: { connect: { id: eventId } },
      },
    });
  }

  async addSponsor(eventId: string, data: Omit<Prisma.SponsorCreateInput, 'event'>) {
    return this.prisma.sponsor.create({
      data: {
        ...data,
        event: { connect: { id: eventId } },
      },
    });
  }

  async getAdminAnalytics() {
    const totalUsers = await this.prisma.user.count();
    const totalEvents = await this.prisma.event.count();
    const totalBookings = await this.prisma.booking.count();
    
    // Calculate total revenue
    const bookings = await this.prisma.booking.findMany({
      where: { status: 'CONFIRMED' },
      select: { totalAmount: true },
    });
    const totalRevenue = bookings.reduce((sum, b) => sum + b.totalAmount, 0);

    return {
      totalUsers,
      totalEvents,
      totalBookings,
      totalRevenue,
    };
  }
}
