import { Controller, Get, Post, Put, Delete, Body, Param, UseGuards } from '@nestjs/common';
import { EventsService } from './events.service';
import { Event, Prisma } from '@prisma/client';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '../auth/roles.guard';
import { Roles } from '../auth/roles.decorator';

@Controller('events')
export class EventsController {
  constructor(private readonly eventsService: EventsService) {}

  @Get()
  async findAll(): Promise<Event[]> {
    return this.eventsService.findAll();
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Get('admin/analytics')
  async getAdminAnalytics() {
    return this.eventsService.getAdminAnalytics();
  }

  @Get(':id')
  async findOne(@Param('id') id: string) {
    return this.eventsService.findOne(id);
  }

  @Post('seed')
  async seed(): Promise<{ message: string }> {
    await this.eventsService.create({
      title: 'Arijit Singh Live Concert',
      date: new Date('2026-07-15T18:00:00Z'),
      location: 'Jio World Garden, Mumbai',
      imageUrl: 'https://images.unsplash.com/photo-1540039155732-68473682dc10?w=800',
      price: 2500,
      category: 'Music',
      description: 'Experience the magic of Arijit Singh live in Mumbai.',
    });

    await this.eventsService.create({
      title: 'Google I/O Extended',
      date: new Date('2026-08-05T09:00:00Z'),
      location: 'Bangalore International Centre',
      imageUrl: 'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=800',
      price: 500,
      category: 'Tech',
      description: 'Join developers to discuss the latest Google technologies.',
    });

    return { message: 'Seeding complete!' };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post()
  async create(@Body() eventData: Prisma.EventCreateInput): Promise<Event> {
    if (eventData.date && typeof eventData.date === 'string') {
      eventData.date = new Date(eventData.date);
    }
    return this.eventsService.create(eventData);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Put(':id')
  async update(@Param('id') id: string, @Body() eventData: Prisma.EventUpdateInput) {
    if (eventData.date && typeof eventData.date === 'string') {
      eventData.date = new Date(eventData.date);
    }
    return this.eventsService.update(id, eventData);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Delete(':id')
  async remove(@Param('id') id: string) {
    return this.eventsService.remove(id);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post(':id/tickets')
  async addTicketType(
    @Param('id') eventId: string,
    @Body() ticketData: Omit<Prisma.TicketTypeCreateInput, 'event'>
  ) {
    return this.eventsService.addTicketType(eventId, ticketData);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post(':id/sponsors')
  async addSponsor(
    @Param('id') eventId: string,
    @Body() sponsorData: Omit<Prisma.SponsorCreateInput, 'event'>
  ) {
    return this.eventsService.addSponsor(eventId, sponsorData);
  }
}
