import { Controller, Post, Body, Get, Query } from '@nestjs/common';
import { BookingsService, CreateBookingDto } from './bookings.service';

@Controller('bookings')
export class BookingsController {
  constructor(private readonly bookingsService: BookingsService) {}

  @Post()
  async createBooking(@Body() dto: CreateBookingDto) {
    return this.bookingsService.createBooking(dto);
  }

  @Get('my-tickets')
  async getMyTickets(@Query('email') email: string) {
    return this.bookingsService.getUserBookings(email);
  }
}
