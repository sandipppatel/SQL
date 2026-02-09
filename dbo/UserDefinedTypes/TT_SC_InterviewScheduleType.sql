CREATE TYPE [dbo].[TT_SC_InterviewScheduleType] AS TABLE (
    [ID]                     INT         NULL,
    [InterviewTimeSlotTxnID] INT         NULL,
    [InterviewDateTime]      DATETIME    NOT NULL,
    [InterviewStartTime]     VARCHAR (8) NULL,
    [InterviewEndTime]       VARCHAR (8) NULL);


GO

