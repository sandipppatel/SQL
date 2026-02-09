CREATE TABLE [dbo].[VendorAddressTxn] (
    [VendorAddressTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [AddressID]          INT              NOT NULL,
    [VendorID]           INT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_VendorAddressTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VendorAddressTxn] PRIMARY KEY CLUSTERED ([VendorAddressTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VendorAddressTxn_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_VendorAddressTxn_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO

