CREATE TABLE [dbo].[QBTimesheet_BackupJun2018] (
    [QBTimesheetID]      INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentMasterID] INT              NOT NULL,
    [ClientID]           INT              NOT NULL,
    [QBTWeekNo]          INT              NOT NULL,
    [QBTYear]            INT              NOT NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO

