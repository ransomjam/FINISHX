-- Add isAi flag to identify autonomous FinishX Coach accounts safely
ALTER TABLE "User" ADD COLUMN IF NOT EXISTS "isAi" BOOLEAN NOT NULL DEFAULT false;
