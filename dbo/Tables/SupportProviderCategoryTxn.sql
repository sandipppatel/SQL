CREATE TABLE [dbo].[SupportProviderCategoryTxn] (
    [SupportProviderCategoryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ProviderCategoryID]           INT              NOT NULL,
    [SupportProviderID]            INT              NULL,
    [Comment]                      NVARCHAR (300)   NULL,
    [CreatedBy]                    INT              NULL,
    [CreatedDate]                  DATETIME         NULL,
    [ModifiedBy]                   INT              NULL,
    [ModifiedDate]                 DATETIME         NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderCategoryTxn] PRIMARY KEY CLUSTERED ([SupportProviderCategoryTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderCategoryTxn_ProviderCategoryMaster] FOREIGN KEY ([ProviderCategoryID]) REFERENCES [dbo].[ProviderCategoryMaster] ([ProviderCategoryID]),
    CONSTRAINT [FK_SupportProviderCategoryTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

