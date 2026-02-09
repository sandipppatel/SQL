CREATE TABLE [dbo].[QBTimesheetApprovedTxn] (
    [QBTimesheetApprovedTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [QBTimesheetID]            INT              NOT NULL,
    [IsApproved]               BIT              NOT NULL,
    [ApprovedBy]               INT              NULL,
    [ApprovedDate]             DATETIME         CONSTRAINT [DF_QBTimesheetApprovedTxn_ApprovedDate] DEFAULT (getdate()) NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_QBTimesheetApprovedTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [Description]              NVARCHAR (500)   NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_QBTimesheetApprovedTxn] PRIMARY KEY CLUSTERED ([QBTimesheetApprovedTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_QBTimesheetApprovedtxn_QBTimesheet] FOREIGN KEY ([QBTimesheetID]) REFERENCES [dbo].[QBTimesheet] ([QBTimesheetID])
);


GO

CREATE NONCLUSTERED INDEX [IX_QBTimesheetApprovedTxn_QBTimesheetID]
    ON [dbo].[QBTimesheetApprovedTxn]([QBTimesheetID] ASC) WITH (FILLFACTOR = 90);


GO

