import { Router } from 'express';
import { groupsController } from './groups.controller';
import { authenticate } from '../../middleware/authenticate';
import { validateBody } from '../../middleware/validate';
import {
  addGroupMemberSchema,
  addReactionSchema,
  createGroupActivitySchema,
  createGroupSchema,
  createGroupTaskSchema,
  sendGroupMessageSchema,
  updateGroupTaskSchema,
} from './groups.schema';

export const groupsRouter = Router();

groupsRouter.use(authenticate);

groupsRouter.post('/', validateBody(createGroupSchema), groupsController.createGroup);
groupsRouter.get('/my', groupsController.getMyGroup);
groupsRouter.get('/my-groups', groupsController.getMyGroups);
groupsRouter.get('/discover', groupsController.discover);
groupsRouter.get('/tasks/my', groupsController.getMyAssignedTasks);
groupsRouter.get('/:id', groupsController.getDetails);
groupsRouter.delete('/:id', groupsController.deleteGroup);
groupsRouter.post('/:id/join', groupsController.joinGroup);
groupsRouter.post(
  '/:id/members',
  validateBody(addGroupMemberSchema),
  groupsController.addMember
);
groupsRouter.delete('/:id/members/:memberUserId', groupsController.removeMember);
groupsRouter.get('/:id/tasks', groupsController.getTasks);
groupsRouter.post(
  '/:id/tasks',
  validateBody(createGroupTaskSchema),
  groupsController.createTask
);
groupsRouter.patch(
  '/:id/tasks/:taskId',
  validateBody(updateGroupTaskSchema),
  groupsController.updateTaskStatus
);
groupsRouter.delete('/:id/tasks/:taskId', groupsController.deleteTask);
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
