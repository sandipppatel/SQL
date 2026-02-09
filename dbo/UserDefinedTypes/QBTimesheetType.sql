CREATE TYPE [dbo].[QBTimesheetType] AS TABLE (
    [ID]               INT           NULL,
    [QBHours]          VARCHAR (6)   NULL,
    [QBTPayRollTypeID] INT           NULL,
    [QBTNotes]         VARCHAR (500) NULL,
    [QBTIsBillable]    BIT           NULL);


GO

