CREATE TABLE [dbo].[EmailToVendorBCC] (
    [EmailToVendorBCCID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToVendorID]    INT              NOT NULL,
    [BCCTo]              VARCHAR (MAX)    NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_EmailToVendorBCC_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToVendorBCCID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToVendorBCC_] FOREIGN KEY ([EmailToVendorID]) REFERENCES [dbo].[EmailToVendor] ([EmailToVendorID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

