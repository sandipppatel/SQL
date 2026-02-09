CREATE TABLE [dbo].[QBTimesheetWorkedHours_BackupJun2018] (
    [QBTimesheetWorkedHoursID] INT              IDENTITY (1, 1) NOT NULL,
    [QBTimesheetID]            INT              NOT NULL,
    [QBTDated]                 DATE             NOT NULL,
    [QBTHoursWorked]           NUMERIC (5, 2)   NOT NULL,
    [QBTPayRollTypeID]         INT              NULL,
    [QBTNotes]                 VARCHAR (500)    NULL,
    [QBTIsBillable]            BIT              NOT NULL,
    [IsDeleted]                BIT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL
);


GO

