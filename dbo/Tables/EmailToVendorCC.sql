CREATE TABLE [dbo].[EmailToVendorCC] (
    [EmailToVendorCCID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToVendorID]   INT              NOT NULL,
    [CCTo]              VARCHAR (MAX)    NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_EmailToVendorCC_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToVendorCCID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToVendorCC_] FOREIGN KEY ([EmailToVendorID]) REFERENCES [dbo].[EmailToVendor] ([EmailToVendorID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

