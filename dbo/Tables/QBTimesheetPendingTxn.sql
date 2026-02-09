CREATE TABLE [dbo].[QBTimesheetPendingTxn] (
    [QBTimesheetPendingTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [QBTimesheetID]           INT              NOT NULL,
    [CreatedDate]             DATETIME         DEFAULT (getdate()) NOT NULL,
    [CompanyID]               INT              CONSTRAINT [DF__QBTimeshe__Compa__72346E93] DEFAULT ((1)) NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([QBTimesheetPendingTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([QBTimesheetID]) REFERENCES [dbo].[QBTimesheet] ([QBTimesheetID])
);


GO

