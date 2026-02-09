CREATE TABLE [dbo].[SupportProviderRegionServedTxn] (
    [RegionServedTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RegionServedID]    INT              NOT NULL,
    [SupportProviderID] INT              NOT NULL,
    [CreatedBy]         INT              NULL,
    [CreatedDate]       DATETIME         NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderRegionServedTxn] PRIMARY KEY CLUSTERED ([RegionServedTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderRegionServedTxn_RegionServedMaster] FOREIGN KEY ([RegionServedID]) REFERENCES [dbo].[RegionServedMaster] ([RegionServedID]),
    CONSTRAINT [FK_SupportProviderRegionServedTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

