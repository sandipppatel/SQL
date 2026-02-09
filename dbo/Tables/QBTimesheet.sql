CREATE TABLE [dbo].[QBTimesheet] (
    [QBTimesheetID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentMasterID] INT              NOT NULL,
    [ClientID]           INT              NOT NULL,
    [QBTWeekNo]          INT              NOT NULL,
    [QBTYear]            INT              NOT NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_QBTimesheet_CreatedDate] DEFAULT (getdate()) NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         CONSTRAINT [DF_QBTimesheet_ModifiedDate] DEFAULT (getdate()) NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_QBTimesheet_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsInvoice]          BIT              NULL,
    [IsSubmit]           BIT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_QBTimesheet] PRIMARY KEY CLUSTERED ([QBTimesheetID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_QBTimesheet_EmploymentMaster] FOREIGN KEY ([EmploymentMasterID]) REFERENCES [dbo].[EmploymentMaster] ([EmploymentMasterID]),
    CONSTRAINT [FK_QBTimesheet_financeClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[FinanceClientMaster] ([FinanceClientID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_EmploymentMasterID_QBTWeekNo]
    ON [dbo].[QBTimesheet]([EmploymentMasterID] ASC, [QBTWeekNo] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_QBTimesheet_ClientID]
    ON [dbo].[QBTimesheet]([ClientID] ASC)
    INCLUDE([QBTimesheetID]) WITH (FILLFACTOR = 90);


GO

