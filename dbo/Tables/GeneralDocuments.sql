CREATE TABLE [dbo].[GeneralDocuments] (
    [GeneralDocumentsID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DocumentTitle]      VARCHAR (255)    NOT NULL,
    [Description]        VARCHAR (MAX)    NULL,
    [InUse]              BIT              CONSTRAINT [DF_GeneralDocuments_InUse] DEFAULT ((1)) NOT NULL,
    [FileName]           VARCHAR (255)    NOT NULL,
    [FileType]           VARCHAR (255)    NOT NULL,
    [FileExtension]      VARCHAR (255)    NOT NULL,
    [FileContent]        VARBINARY (MAX)  NOT NULL,
    [FileUploadedDate]   DATETIME         CONSTRAINT [DF_GeneralDocuments_FileUploadedDate] DEFAULT (getdate()) NOT NULL,
    [FileUploadedBy]     INT              NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_GeneralDocuments_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_GeneralDocuments] PRIMARY KEY CLUSTERED ([GeneralDocumentsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

