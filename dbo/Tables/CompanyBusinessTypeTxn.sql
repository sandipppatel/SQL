CREATE TABLE [dbo].[CompanyBusinessTypeTxn] (
    [CompanyBusinessTypeTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [BusinessTypeID]           INT              NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_CompanyBusinessTypeTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyBusinessTypeTxn] PRIMARY KEY CLUSTERED ([CompanyBusinessTypeTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CompanyBusinessTypeTxn_BusinessTypeMaster] FOREIGN KEY ([BusinessTypeID]) REFERENCES [dbo].[BusinessTypeMaster] ([BusinessTypeID])
);


GO

