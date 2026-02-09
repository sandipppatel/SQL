CREATE TABLE [dbo].[EmailSentAttachmentTxn] (
    [EmailSentAttachmentTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailSentMasterId]        INT              NOT NULL,
    [AttachmentName]           VARCHAR (300)    NOT NULL,
    [AttachedDocument]         VARBINARY (MAX)  NOT NULL,
    [DocumentExtension]        VARCHAR (10)     NOT NULL,
    [DocumentType]             VARCHAR (255)    NOT NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [CreatedBy]                VARCHAR (255)    NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailSentAttachmentTxn] PRIMARY KEY CLUSTERED ([EmailSentAttachmentTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

