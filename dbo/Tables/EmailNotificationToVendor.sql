CREATE TABLE [dbo].[EmailNotificationToVendor] (
    [ENVID]              INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToVendorID]    INT              NOT NULL,
    [ActualSendDatetime] DATETIME         NOT NULL,
    [IsEmailSent]        BIT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_EmailNotificationToVendor_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailNotificationToVendor] PRIMARY KEY CLUSTERED ([ENVID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailNotificationToVendor_EmailToVendor] FOREIGN KEY ([EmailToVendorID]) REFERENCES [dbo].[EmailToVendor] ([EmailToVendorID])
);


GO

