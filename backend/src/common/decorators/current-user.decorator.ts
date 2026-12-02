import { createParamDecorator, ExecutionContext } from '@nestjs/common';
import { Gender, Role } from '@prisma/client';

export interface AuthenticatedUser {
  user_id: string;
  email: string;
  role: Role;
  gender: Gender;
  full_name: string;
}

export const CurrentUser = createParamDecorator(
  (data: keyof AuthenticatedUser | undefined, ctx: ExecutionContext) => {
    const request = ctx.switchToHttp().getRequest();
    const user: AuthenticatedUser | undefined = request.user;
    if (!user) return undefined;
    return data ? user[data] : user;
  },
);
