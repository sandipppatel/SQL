CREATE TABLE [dbo].[SupportProviderAddressTxn] (
    [SupportProviderAddressTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [AddressID]                   INT              NOT NULL,
    [SupportProviderID]           INT              NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    [CreatedBy]                   INT              NULL,
    [CreatedDate]                 DATETIME         NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    CONSTRAINT [PK_SupportProviderAddressTxn] PRIMARY KEY CLUSTERED ([SupportProviderAddressTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderAddressTxn_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]) NOT FOR REPLICATION,
    CONSTRAINT [FK_SupportProviderAddressTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

