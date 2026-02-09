CREATE TABLE [dbo].[SupportProviderAgeGroupSupportTxn] (
    [SupportProviderAgeGroupSupportTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [AgeGroupSupportID]                   TINYINT          NULL,
    [SupportProviderID]                   INT              NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderAgeGroupSupportTxn] PRIMARY KEY CLUSTERED ([SupportProviderAgeGroupSupportTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderAgeGroupSupportTxn_AgeGroupSupportMaster] FOREIGN KEY ([AgeGroupSupportID]) REFERENCES [dbo].[AgeGroupSupportMaster] ([AgeGroupSupportID]),
    CONSTRAINT [FK_SupportProviderAgeGroupSupportTxn_CompanyMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

