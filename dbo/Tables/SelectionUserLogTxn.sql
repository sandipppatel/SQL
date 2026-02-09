CREATE TABLE [dbo].[SelectionUserLogTxn] (
    [SelectionUserLogTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]           INT              NOT NULL,
    [UserID]                INT              NOT NULL,
    [ActionID]              TINYINT          NOT NULL,
    [HiringStatusID]        TINYINT          NULL,
    [ActionTakenDate]       DATETIME         CONSTRAINT [DF_SelectionUserLogTxn_ActionTakenDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_SelectionUserLogTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SelectionUserLogTxn] PRIMARY KEY CLUSTERED ([SelectionUserLogTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SelectionUserLogTxn_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID]),
    CONSTRAINT [FK_SelectionUserLogTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SelectionUserLogTxn_SelectionID_ActionID_HiringStatusID]
    ON [dbo].[SelectionUserLogTxn]([SelectionID] ASC, [ActionID] ASC, [HiringStatusID] ASC) WITH (FILLFACTOR = 90);


GO

