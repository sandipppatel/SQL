CREATE TABLE [dbo].[AnnualIncentiveApprovedTxn] (
    [AnnualIncentiveApprovedTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MultipleSelectionID]          INT              NOT NULL,
    [AnnualIncentiveApprovedDate]  DATETIME         NOT NULL,
    [UserID]                       INT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_AnnualIncentiveApprovedTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AnnualIncentiveApprovedTxn] PRIMARY KEY CLUSTERED ([AnnualIncentiveApprovedTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_AnnualIncentiveApprovedTxn_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    CONSTRAINT [FK_AnnualIncentiveApprovedTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

