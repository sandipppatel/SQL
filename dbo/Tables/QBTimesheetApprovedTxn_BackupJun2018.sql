CREATE TABLE [dbo].[QBTimesheetApprovedTxn_BackupJun2018] (
    [QBTimesheetApprovedTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [QBTimesheetID]            INT              NOT NULL,
    [IsApproved]               BIT              NOT NULL,
    [ApprovedBy]               INT              NULL,
    [ApprovedDate]             DATETIME         NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL
);


GO

