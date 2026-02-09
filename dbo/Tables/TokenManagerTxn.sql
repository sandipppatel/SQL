CREATE TABLE [dbo].[TokenManagerTxn] (
    [TokenID]   INT              IDENTITY (1, 1) NOT NULL,
    [TokenKey]  VARCHAR (100)    NOT NULL,
    [IssuedOn]  DATETIME         NOT NULL,
    [ExpiresOn] DATETIME         NOT NULL,
    [CreatedOn] DATETIME         NOT NULL,
    [CompanyID] INT              NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TokenManagerTxn] PRIMARY KEY CLUSTERED ([TokenID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TokenManagerTxn_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO

