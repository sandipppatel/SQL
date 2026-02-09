CREATE TABLE [dbo].[SupportProviderJobAlertCategoryTxn] (
    [SupportProviderJobAlertCategoryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderJobAlertID]            INT              NOT NULL,
    [CategoryID]                           INT              NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SupportProviderJobAlertCategoryTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderJobAlertCategoryTxn_CategoryMaster] FOREIGN KEY ([CategoryID]) REFERENCES [dbo].[CategoryMaster] ([CategoryID]),
    CONSTRAINT [FK_SupportProviderJobAlertCategoryTxnSupportProviderJobAlert] FOREIGN KEY ([SupportProviderJobAlertID]) REFERENCES [dbo].[SupportProviderJobAlert] ([SupportProviderJobAlertID])
);


GO

