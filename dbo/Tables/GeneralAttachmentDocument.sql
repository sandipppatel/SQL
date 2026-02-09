CREATE TABLE [dbo].[GeneralAttachmentDocument] (
    [GeneralAttachmentDocumentID] INT              IDENTITY (1, 1) NOT NULL,
    [FileDocument]                VARBINARY (MAX)  NOT NULL,
    [FileType]                    VARCHAR (255)    NOT NULL,
    [FileExtension]               VARCHAR (10)     NOT NULL,
    [FileName]                    VARCHAR (300)    NOT NULL,
    [Description]                 VARCHAR (255)    NULL,
    [ClientID]                    INT              NOT NULL,
    [CreatedBy]                   INT              NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [DF_GeneralAttachmentDocument_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_GeneralAttachmentDocument_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [DocumentType]                INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_GeneralAttachmentDocument] PRIMARY KEY CLUSTERED ([GeneralAttachmentDocumentID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

