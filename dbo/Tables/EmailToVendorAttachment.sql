CREATE TABLE [dbo].[EmailToVendorAttachment] (
    [EmailToVendorAttachmentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToVendorID]           INT              NOT NULL,
    [AttachmentName]            VARCHAR (300)    NULL,
    [AttachedDocument]          VARBINARY (MAX)  NULL,
    [DocumentExtension]         VARCHAR (10)     NULL,
    [DocumentType]              VARCHAR (255)    NULL,
    [CreatedModifiedDate]       DATETIME         NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_EmailToVendorAttachment_CompanyMaster] DEFAULT ((1)) NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToVendorAttachmentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToVendorAttachment] FOREIGN KEY ([EmailToVendorID]) REFERENCES [dbo].[EmailToVendor] ([EmailToVendorID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

