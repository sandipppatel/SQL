CREATE TABLE [dbo].[SupportProviderGovtAgencyCategoryTxn] (
    [SupportProviderGovtAgencyCategoryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [GovtAgencyCategoryID]                   INT              NOT NULL,
    [SupportProviderID]                      INT              NULL,
    [Comment]                                NVARCHAR (300)   NULL,
    [CreatedBy]                              INT              NULL,
    [CreatedDate]                            DATETIME         NULL,
    [ModifiedBy]                             INT              NULL,
    [ModifiedDate]                           DATETIME         NULL,
    [LinkID]                                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderGovtAgencyCategoryTxn] PRIMARY KEY CLUSTERED ([SupportProviderGovtAgencyCategoryTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderGovtAgencyCategoryTxn_GovtAgencyCategoryMaster] FOREIGN KEY ([GovtAgencyCategoryID]) REFERENCES [dbo].[GovtAgencyCategoryMaster] ([GovtAgencyCategoryID]),
    CONSTRAINT [FK_SupportProviderGovtAgencyCategoryTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

