CREATE TABLE [dbo].[UserCompanyTxn] (
    [UserCompanyTxnID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]              INT              NOT NULL,
    [ClientAccountTypeID] INT              NOT NULL,
    [FromEmailID]         INT              NOT NULL,
    [IsActive]            BIT              NOT NULL,
    [IsDefaultLogin]      BIT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_UserCompanyTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserCompanyTxn] PRIMARY KEY CLUSTERED ([UserCompanyTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserCompanyTxn_ClientAccountType] FOREIGN KEY ([ClientAccountTypeID]) REFERENCES [dbo].[ClientAccountType] ([ClientAccountTypeID]),
    CONSTRAINT [FK_UserCompanyTxn_FromEmailMaster] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID]),
    CONSTRAINT [FK_UserCompanyTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_ClientAccountTypeID]
    ON [dbo].[UserCompanyTxn]([ClientAccountTypeID] ASC)
    INCLUDE([UserID], [FromEmailID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_IsActive_CompanyID]
    ON [dbo].[UserCompanyTxn]([IsActive] ASC, [CompanyID] ASC)
    INCLUDE([UserID], [ClientAccountTypeID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_UserID_ClientAccountTypeID]
    ON [dbo].[UserCompanyTxn]([UserID] ASC, [ClientAccountTypeID] ASC)
    INCLUDE([FromEmailID]) WITH (FILLFACTOR = 90);


GO

