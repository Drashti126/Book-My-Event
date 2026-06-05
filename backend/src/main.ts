import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  app.enableCors(); // allow all connections
  await app.listen(process.env.PORT ?? 3000, '0.0.0.0');
}
bootstrap();
