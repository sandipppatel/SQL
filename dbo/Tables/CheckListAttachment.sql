CREATE TABLE [dbo].[CheckListAttachment] (
    [CheckListAttachmentID] INT              IDENTITY (1, 1) NOT NULL,
    [CheckListProcessTXNID] INT              NOT NULL,
    [AttachmentName]        VARCHAR (300)    NULL,
    [AttachedDocument]      VARBINARY (MAX)  NULL,
    [DocumentExtension]     VARCHAR (10)     NULL,
    [DocumentType]          VARCHAR (255)    NULL,
    [CreatedModifiedDate]   DATETIME         NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CheckListAttachment] PRIMARY KEY CLUSTERED ([CheckListAttachmentID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CheckListAttachment_CheckListProcessTxn] FOREIGN KEY ([CheckListProcessTXNID], [CompanyID]) REFERENCES [dbo].[CheckListProcessTXN] ([CheckListProcessTXNID], [CompanyID])
);


GO

