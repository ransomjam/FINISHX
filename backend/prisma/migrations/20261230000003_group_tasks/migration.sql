-- Add GroupTaskStatus enum and GroupTask table (idempotent)
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'GroupTaskStatus') THEN
    CREATE TYPE "GroupTaskStatus" AS ENUM ('PENDING', 'COMPLETED');
  END IF;
END
$$;

CREATE TABLE IF NOT EXISTS "GroupTask" (
  "id" TEXT NOT NULL,
  "groupId" TEXT NOT NULL,
  "title" TEXT NOT NULL,
  "description" TEXT,
  "assignedToId" TEXT,
  "createdById" TEXT NOT NULL,
  "dueDate" TIMESTAMP(3),
  "status" "GroupTaskStatus" NOT NULL DEFAULT 'PENDING',
  "completedAt" TIMESTAMP(3),
  "lastRemindedAt" TIMESTAMP(3),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "GroupTask_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "GroupTask_groupId_status_idx" ON "GroupTask"("groupId", "status");
CREATE INDEX IF NOT EXISTS "GroupTask_assignedToId_status_idx" ON "GroupTask"("assignedToId", "status");

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'GroupTask_groupId_fkey'
  ) THEN
    ALTER TABLE "GroupTask"
      ADD CONSTRAINT "GroupTask_groupId_fkey"
      FOREIGN KEY ("groupId") REFERENCES "AccountabilityGroup"("id")
      ON DELETE CASCADE ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'GroupTask_assignedToId_fkey'
  ) THEN
    ALTER TABLE "GroupTask"
      ADD CONSTRAINT "GroupTask_assignedToId_fkey"
      FOREIGN KEY ("assignedToId") REFERENCES "User"("id")
      ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'GroupTask_createdById_fkey'
  ) THEN
    ALTER TABLE "GroupTask"
      ADD CONSTRAINT "GroupTask_createdById_fkey"
      FOREIGN KEY ("createdById") REFERENCES "User"("id")
      ON DELETE CASCADE ON UPDATE CASCADE;
  END IF;
END
$$;
