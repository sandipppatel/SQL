CREATE TABLE [dbo].[ProspectiveVendor] (
    [ProspectiveVendorID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ProspectiveID]       INT              NOT NULL,
    [VendorID]            INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ProspectiveVendor_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProspectiveVendor] PRIMARY KEY CLUSTERED ([ProspectiveVendorID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ProspectiveVendor_ProspectiveMaster] FOREIGN KEY ([ProspectiveID]) REFERENCES [dbo].[ProspectiveMaster] ([ProspectiveID]),
    CONSTRAINT [FK_ProspectiveVendor_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO

