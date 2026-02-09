CREATE TABLE [dbo].[CompanyAgeGroupSupportTxn] (
    [CompanyAgeGroupSupportTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [AgeGroupSupportID]           TINYINT          NULL,
    [CompanyID]                   INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyAgeGroupSupportTxn] PRIMARY KEY CLUSTERED ([CompanyAgeGroupSupportTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CompanyAgeGroupSupportTxn_AgeGroupSupportMaster] FOREIGN KEY ([AgeGroupSupportID]) REFERENCES [dbo].[AgeGroupSupportMaster] ([AgeGroupSupportID]),
    CONSTRAINT [FK_CompanyAgeGroupSupportTxn_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO

