CREATE TABLE [dbo].[IncentiveConfirmationTxn] (
    [IncentiveConfirmationTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SelectionID]                INT              NOT NULL,
    [UserID]                     INT              NOT NULL,
    [IsApproved]                 BIT              NOT NULL,
    [IsPaid]                     BIT              NOT NULL,
    [CreationDate]               DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreationBy]                 INT              NOT NULL,
    [ModificationDate]           DATETIME         NULL,
    [ModificationBy]             INT              NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_IncentiveConfirmationTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IncentiveConfirmationTxn] PRIMARY KEY CLUSTERED ([IncentiveConfirmationTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_IncentiveActionTxn_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID]),
    CONSTRAINT [FK_IncentiveActionTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

