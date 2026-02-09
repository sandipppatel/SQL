CREATE TABLE [dbo].[UserMemberTxn] (
    [UserMemberTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]          INT              NOT NULL,
    [CompanyID]       INT              NOT NULL,
    [CreatedBy]       INT              NULL,
    [CreatedDate]     DATETIME         NULL,
    [ModifiedBy]      INT              NULL,
    [ModifiedDate]    INT              NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserMemberTxn] PRIMARY KEY CLUSTERED ([UserMemberTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserMemberTxn_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID]),
    CONSTRAINT [FK_UserMemberTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

