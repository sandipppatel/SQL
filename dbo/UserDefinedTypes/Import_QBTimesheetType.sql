CREATE TYPE [dbo].[Import_QBTimesheetType] AS TABLE (
    [ID]               INT           NULL,
    [QBHours]          VARCHAR (6)   NULL,
    [QBTPayRollTypeID] INT           NULL,
    [QBTNotes]         VARCHAR (500) NULL,
    [QBTIsBillable]    BIT           NULL,
    [QBTWeekNo]        INT           NULL,
    [EmployeeName]     VARCHAR (100) NULL,
    [QBTDate]          DATE          NOT NULL,
    [IsChecked]        BIT           NOT NULL,
    [ApprovedDate]     DATE          NULL,
    [TimesheetStatus]  VARCHAR (150) NULL);


GO

