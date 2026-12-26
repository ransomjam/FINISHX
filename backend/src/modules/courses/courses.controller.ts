import { Request, Response, NextFunction } from 'express';
import { coursesService } from './courses.service';
import { sendSuccess } from '../../common/utils/response';

export class CoursesController {
  list(req: Request, res: Response, next: NextFunction): void {
    try {
      const items = coursesService.listCourses({
        search: req.query.search as string | undefined,
        category: req.query.category as string | undefined,
        costTier: req.query.costTier as string | undefined,
        level: req.query.level as string | undefined,
        featured: req.query.featured === 'true',
        popular: req.query.popular === 'true',
      });
      sendSuccess(res, items, undefined, 200, { total: items.length });
    } catch (error) {
      next(error);
    }
  }

  categories(_req: Request, res: Response, next: NextFunction): void {
    try {
      sendSuccess(res, coursesService.getCategories());
    } catch (error) {
      next(error);
    }
  }

  getById(req: Request, res: Response, next: NextFunction): void {
    try {
      const course = coursesService.getCourseById(req.params.id);
      sendSuccess(res, course);
    } catch (error) {
      next(error);
    }
  }
}

export const coursesController = new CoursesController();
