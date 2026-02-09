CREATE TABLE [dbo].[VendorTIN] (
    [VendorTINID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VendorTINumber] INT              NOT NULL,
    [VendorID]       INT              NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_VendorTIN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VendorTIN] PRIMARY KEY CLUSTERED ([VendorTINID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VendorTIN_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO

