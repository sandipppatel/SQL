CREATE TABLE [dbo].[QBTimesheetRejectTxn] (
    [QBTimesheetRejectTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [QBTimesheetID]          INT              NOT NULL,
    [IsReject]               BIT              NOT NULL,
    [RejectBy]               INT              NULL,
    [RejectDate]             DATETIME         CONSTRAINT [DF_QBTimesheetRejectTxn_RejectDate] DEFAULT (getdate()) NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_QBTimesheetRejectTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [Description]            NVARCHAR (500)   NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_QBTimesheetRejectTxn] PRIMARY KEY CLUSTERED ([QBTimesheetRejectTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

