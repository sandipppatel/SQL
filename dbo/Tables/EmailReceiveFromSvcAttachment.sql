CREATE TABLE [dbo].[EmailReceiveFromSvcAttachment] (
    [EmailReceiveFromSvcAttachmentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]           INT              NOT NULL,
    [AttachmentName]                  VARCHAR (300)    NULL,
    [AttachedDocument]                VARBINARY (MAX)  NULL,
    [DocumentExtension]               VARCHAR (10)     NULL,
    [DocumentType]                    VARCHAR (255)    NULL,
    [CreatedModifiedDate]             DATETIME         NULL,
    [CompanyID]                       TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcAttachment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__EmailReceiveFrom__1F198FD4] PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcAttachmentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Email__4944D3CA] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailReceiveFromSvcAttachment_EmailReceiveFromSvcID]
    ON [dbo].[EmailReceiveFromSvcAttachment]([EmailReceiveFromSvcID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[EmailReceiveFromSvcAttachment]
    ([AttachmentName] LANGUAGE 1033, [AttachedDocument] TYPE COLUMN [DocumentExtension] LANGUAGE 1033)
    KEY INDEX [PK__EmailReceiveFrom__1F198FD4]
    ON [EmailReceiveFromSvcAttachmentCatalog];


GO

