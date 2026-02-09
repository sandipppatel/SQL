CREATE TABLE [dbo].[ProviderCategoryTxn] (
    [ProviderCategoryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ProviderCategoryID]    INT              NOT NULL,
    [CompanyID]             INT              NULL,
    [Comment]               NVARCHAR (300)   NULL,
    [CreatedBy]             INT              NULL,
    [CreatedDate]           DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [ServiceProviderID]     INT              NULL,
    CONSTRAINT [PK_ProviderCategoryTxn] PRIMARY KEY CLUSTERED ([ProviderCategoryTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ProviderCategoryTxn_ProviderCategoryMaster] FOREIGN KEY ([ProviderCategoryID]) REFERENCES [dbo].[ProviderCategoryMaster] ([ProviderCategoryID])
);


GO

