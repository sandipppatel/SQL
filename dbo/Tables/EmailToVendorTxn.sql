CREATE TABLE [dbo].[EmailToVendorTxn] (
    [EmailToVendorTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToVendorID]    INT              NOT NULL,
    [VendorID]           INT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_EmailToVendorTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailToVendorTxn] PRIMARY KEY CLUSTERED ([EmailToVendorTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToVendorTxn_EmailToVendor] FOREIGN KEY ([EmailToVendorID]) REFERENCES [dbo].[EmailToVendor] ([EmailToVendorID]),
    CONSTRAINT [FK_EmailToVendorTxn_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO

