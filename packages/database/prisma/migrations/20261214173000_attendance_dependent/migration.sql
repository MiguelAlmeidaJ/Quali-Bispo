ALTER TABLE "FinanceAttendance" ADD COLUMN "dependentId" UUID;
CREATE INDEX "FinanceAttendance_dependentId_performedAt_idx" ON "FinanceAttendance"("dependentId", "performedAt");
ALTER TABLE "FinanceAttendance" ADD CONSTRAINT "FinanceAttendance_dependentId_fkey" FOREIGN KEY ("dependentId") REFERENCES "CardDependent"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
