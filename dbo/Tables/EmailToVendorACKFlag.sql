CREATE TABLE [dbo].[EmailToVendorACKFlag] (
    [EmailToVendorACKFlagID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToVendorID]        INT              NOT NULL,
    [AcknowledgeFlag]        BIT              NULL,
    [AcknowledgeDateAndTime] DATETIME         NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_EmailToVendorACKFlag_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToVendorACKFlagID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToVendorACKFlag] FOREIGN KEY ([EmailToVendorID]) REFERENCES [dbo].[EmailToVendor] ([EmailToVendorID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

