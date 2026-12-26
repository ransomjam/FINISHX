import { Router } from 'express';
import { groupsController } from './groups.controller';
import { authenticate } from '../../middleware/authenticate';
import { validateBody } from '../../middleware/validate';
import {
  addReactionSchema,
  createGroupActivitySchema,
  createGroupSchema,
  sendGroupMessageSchema,
} from './groups.schema';

export const groupsRouter = Router();

groupsRouter.use(authenticate);

groupsRouter.post('/', validateBody(createGroupSchema), groupsController.createGroup);
groupsRouter.get('/my', groupsController.getMyGroup);
groupsRouter.get('/discover', groupsController.discover);
groupsRouter.get('/:id', groupsController.getDetails);
groupsRouter.post('/:id/join', groupsController.joinGroup);
groupsRouter.get('/:id/messages', groupsController.getMessages);
groupsRouter.post(
  '/:id/messages',
  validateBody(sendGroupMessageSchema),
  groupsController.sendMessage
);
groupsRouter.post(
  '/:id/activities',
  validateBody(createGroupActivitySchema),
  groupsController.createActivity
);
groupsRouter.post(
  '/activities/:activityId/react',
  validateBody(addReactionSchema),
  groupsController.addReaction
);
