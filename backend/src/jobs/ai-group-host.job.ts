import { logger } from '../common/logger';
import { aiCoachService } from '../modules/ai-coach/ai-coach.service';

export async function runAiGroupHostJob(): Promise<number> {
  try {
    const messagesPosted = await aiCoachService.runAutonomousGroupCheckIns();
    logger.info(
      `FinishX Coach job complete: ${messagesPosted} autonomous group messages posted`
    );
    return messagesPosted;
  } catch (error) {
    logger.error('Error in FinishX Coach autonomous group job:', error);
    return 0;
  }
}
