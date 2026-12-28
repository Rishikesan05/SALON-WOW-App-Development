import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module';
import { HttpExceptionFilter } from './common/filters/http-exception.filter';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // All routes start with /api/ (e.g., /api/appointments, /api/auth/login)
  app.setGlobalPrefix('api');

  // Allow Flutter mobile app to call this server (Cross-Origin)
  app.enableCors();

  // Standardize error responses and translate database/Prisma errors safely
  app.useGlobalFilters(new HttpExceptionFilter());

  // Auto-validate request bodies using class-validator decorators
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true, // Strip unknown fields from request body
      forbidNonWhitelisted: true, // Throw error if unknown fields sent
      transform: true, // Auto-convert query/path strings to expected DTO types
    }),
  );

  // Interactive OpenAPI / Swagger UI for mobile developers at /api/docs
  const swaggerConfig = new DocumentBuilder()
    .setTitle('Salon WOW API')
    .setDescription(
      'Smart Salon Appointment & Management System REST API (9-Table Production Architecture)',
    )
    .setVersion('1.0.0')
    .addBearerAuth()
    .build();
  const document = SwaggerModule.createDocument(app, swaggerConfig);
  SwaggerModule.setup('api/docs', app, document);

  const port = process.env.PORT || 3000;
  await app.listen(port, '0.0.0.0');
  console.log(`Salon WOW API running on port ${port}`);
}
bootstrap();
