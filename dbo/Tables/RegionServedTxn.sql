CREATE TABLE [dbo].[RegionServedTxn] (
    [RegionServedTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RegionServedID]    INT              NOT NULL,
    [CompanyID]         INT              NOT NULL,
    [CreatedBy]         INT              NULL,
    [CreatedDate]       DATETIME         NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [ServiceProviderID] INT              NULL,
    CONSTRAINT [PK_RegionServedTxn] PRIMARY KEY CLUSTERED ([RegionServedTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RegionServedTxn_RegionServedMaster] FOREIGN KEY ([RegionServedID]) REFERENCES [dbo].[RegionServedMaster] ([RegionServedID])
);


GO

