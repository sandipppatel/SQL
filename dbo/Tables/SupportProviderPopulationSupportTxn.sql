CREATE TABLE [dbo].[SupportProviderPopulationSupportTxn] (
    [SupportProviderPopulationSupportTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [PopulationSupportID]                   TINYINT          NOT NULL,
    [SupportProviderID]                     INT              NOT NULL,
    [CreatedBy]                             INT              NULL,
    [CreatedDate]                           DATETIME         NULL,
    [ModifiedBy]                            INT              NULL,
    [ModifiedDate]                          DATETIME         NULL,
    [LinkID]                                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderPopulationSupportTxn] PRIMARY KEY CLUSTERED ([SupportProviderPopulationSupportTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderPopulationSupportTxn_PopulationSupportMaster] FOREIGN KEY ([PopulationSupportID]) REFERENCES [dbo].[PopulationSupportMaster] ([PopulationSupportID]),
    CONSTRAINT [FK_SupportProviderPopulationSupportTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

