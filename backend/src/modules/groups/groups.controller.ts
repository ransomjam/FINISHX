import { Request, Response, NextFunction } from 'express';
import { JourneyCategory } from '@prisma/client';
import { groupsService } from './groups.service';
import { sendSuccess } from '../../common/utils/response';

export class GroupsController {
  async createGroup(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const group = await groupsService.createPublicGroup(
        req.user!.userId,
        req.body
      );
      sendSuccess(res, group, undefined, 201);
    } catch (error) {
      next(error);
    }
  }

  async getMyGroup(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const group = await groupsService.getMyGroup(req.user!.userId);
      sendSuccess(res, group);
    } catch (error) {
      next(error);
    }
  }

  async discover(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const category = req.query.category as JourneyCategory | undefined;
      const search = req.query.search as string | undefined;
      const groups = await groupsService.discoverGroups(req.user!.userId, {
        category,
        search,
      });
      sendSuccess(res, groups);
    } catch (error) {
      next(error);
    }
  }

  async getDetails(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const group = await groupsService.getGroupDetails(req.params.id, req.user!.userId);
      sendSuccess(res, group);
    } catch (error) {
      next(error);
    }
  }

  async joinGroup(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const group = await groupsService.joinGroup(req.params.id, req.user!.userId);
      sendSuccess(res, group);
    } catch (error) {
      next(error);
    }
  }

  async getMessages(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const messages = await groupsService.getGroupMessages(req.params.id, req.user!.userId);
      sendSuccess(res, messages);
    } catch (error) {
      next(error);
    }
  }

  async sendMessage(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const message = await groupsService.sendGroupMessage(
        req.params.id,
        req.user!.userId,
        req.body.content
      );
      sendSuccess(res, message, undefined, 201);
    } catch (error) {
      next(error);
    }
  }

  async createActivity(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const activity = await groupsService.createGroupActivity(
        req.params.id,
        req.user!.userId,
        req.body
      );
      sendSuccess(res, activity, undefined, 201);
    } catch (error) {
      next(error);
    }
  }

  async addReaction(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await groupsService.addFeedReaction(
        req.params.activityId,
        req.user!.userId,
        req.body.reactionType
      );
      sendSuccess(res, result);
    } catch (error) {
      next(error);
    }
  }
}

export const groupsController = new GroupsController();
