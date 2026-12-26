import { Router } from 'express';
import { coursesController } from './courses.controller';
import { optionalAuthenticate } from '../../middleware/authenticate';

export const coursesRouter = Router();

coursesRouter.use(optionalAuthenticate);

coursesRouter.get('/', coursesController.list);
coursesRouter.get('/categories', coursesController.categories);
coursesRouter.get('/:id', coursesController.getById);
