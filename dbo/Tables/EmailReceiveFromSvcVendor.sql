CREATE TABLE [dbo].[EmailReceiveFromSvcVendor] (
    [EmailReceiveFromSvcVendorID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]       INT              NOT NULL,
    [VendorID]                    INT              NOT NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcVendor_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcVendorID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Vendo__5887175A] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID]) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT [FK_EmailReceiveFromSvcVendor_EmailReceiveFromSvcMaster] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

