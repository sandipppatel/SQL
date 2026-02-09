CREATE TABLE [dbo].[UserApprovalTxn] (
    [UserApprovalTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]            INT              NOT NULL,
    [StatusID]          INT              NOT NULL,
    [ApprovedBy]        INT              NULL,
    [ApprovedDate]      DATETIME         NULL,
    [LastReminderDate]  DATETIME         NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserApprovalTxn] PRIMARY KEY CLUSTERED ([UserApprovalTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserApprovalTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_UserApprovalTxn_UserMasterApprovedBy] FOREIGN KEY ([ApprovedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

