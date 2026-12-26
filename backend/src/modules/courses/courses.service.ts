import fs from 'fs';
import path from 'path';
import { NotFoundError } from '../../common/errors/app-error';

export interface CourseWeekItem {
  weekNumber: number;
  weekLabel: string;
  milestone: string;
  topicsCovered: string;
  progressBoardLabel: string;
  discussionPrompt: string;
}

export interface CatalogueCourse {
  id: string;
  title: string;
  category: string;
  provider: string;
  shortProvider: string;
  duration: string;
  shortDuration: string;
  estimatedWeeks: number;
  level: string;
  costTier: string;
  costDetails: string;
  bestFor: string;
  courseUrl: string;
  thumbnailUrl: string;
  journeyCategory: string;
  resourceType: string;
  isFeatured: boolean;
  isPopular: boolean;
  weeklyBreakdowns: CourseWeekItem[];
}

export class CoursesService {
  private courses: CatalogueCourse[];

  constructor() {
    const localPath = path.join(__dirname, 'courses.catalogue.json');
    const srcFallback = path.resolve(
      __dirname,
      '../../../src/modules/courses/courses.catalogue.json'
    );
    const filePath = fs.existsSync(localPath) ? localPath : srcFallback;
    const raw = fs.readFileSync(filePath, 'utf-8');
    this.courses = JSON.parse(raw) as CatalogueCourse[];
  }

  listCourses(filters: {
    search?: string;
    category?: string;
    costTier?: string;
    level?: string;
    featured?: boolean;
    popular?: boolean;
  }): CatalogueCourse[] {
    let result = [...this.courses];

    if (filters.category && filters.category !== 'All Categories') {
      result = result.filter((c) => c.category === filters.category);
    }
    if (filters.costTier) {
      result = result.filter((c) => c.costTier === filters.costTier);
    }
    if (filters.level) {
      const lvl = filters.level.toLowerCase();
      result = result.filter((c) => c.level.toLowerCase().includes(lvl));
    }
    if (filters.featured) {
      result = result.filter((c) => c.isFeatured);
    }
    if (filters.popular) {
      result = result.filter((c) => c.isPopular);
    }
    if (filters.search) {
      const q = filters.search.trim().toLowerCase();
      result = result.filter(
        (c) =>
          c.title.toLowerCase().includes(q) ||
          c.provider.toLowerCase().includes(q) ||
          c.category.toLowerCase().includes(q) ||
          c.bestFor.toLowerCase().includes(q)
      );
    }

    return result;
  }

  getCategories(): { category: string; count: number }[] {
    const counts = new Map<string, number>();
    for (const c of this.courses) {
      counts.set(c.category, (counts.get(c.category) ?? 0) + 1);
    }
    return Array.from(counts.entries()).map(([category, count]) => ({
      category,
      count,
    }));
  }

  getCourseById(id: string): CatalogueCourse {
    const found = this.courses.find((c) => c.id.toLowerCase() === id.toLowerCase());
    if (!found) {
      throw new NotFoundError(`Course ${id} not found`);
    }
    return found;
  }
}

export const coursesService = new CoursesService();
