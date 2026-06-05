import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { PrismaModule } from './prisma/prisma.module';
import { EventsModule } from './events/events.module';
import { UsersModule } from './users/users.module';
import { AuthModule } from './auth/auth.module';
import { BookingsModule } from './bookings/bookings.module';

@Module({
  imports: [PrismaModule, EventsModule, UsersModule, AuthModule, BookingsModule],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
