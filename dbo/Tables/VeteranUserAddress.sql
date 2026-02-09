CREATE TABLE [dbo].[VeteranUserAddress] (
    [VeteranUserAddressID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserID]        INT              NOT NULL,
    [AddressID]            INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserAddress] PRIMARY KEY CLUSTERED ([VeteranUserAddressID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserAddress_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_VeteranUserAddress_VeteranUserMaster] FOREIGN KEY ([VeteranUserID]) REFERENCES [dbo].[VeteranUserMaster] ([VeteranUserID])
);


GO

