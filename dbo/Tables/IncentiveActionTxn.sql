CREATE TABLE [dbo].[IncentiveActionTxn] (
    [IncentiveActionTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IncentiveID]          INT              NOT NULL,
    [ActionID]             INT              NOT NULL,
    [IncentiveAmount]      NUMERIC (10, 2)  NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_IncentiveActionTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IncentiveActionTxn] PRIMARY KEY CLUSTERED ([IncentiveActionTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_IncentiveActionTxn_ActionMaster] FOREIGN KEY ([ActionID]) REFERENCES [dbo].[ActionMaster] ([ActionID]),
    CONSTRAINT [FK_IncentiveActionTxn_IncentiveMaster] FOREIGN KEY ([IncentiveID]) REFERENCES [dbo].[IncentiveMaster] ([IncentiveID])
);


GO

