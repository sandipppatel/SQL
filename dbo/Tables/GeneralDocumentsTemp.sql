CREATE TABLE [dbo].[GeneralDocumentsTemp] (
    [GeneralDocumentsID] INT              IDENTITY (1, 1) NOT NULL,
    [DocumentTitle]      VARCHAR (255)    NOT NULL,
    [Description]        VARCHAR (MAX)    NULL,
    [InUse]              BIT              NOT NULL,
    [FileName]           VARCHAR (255)    NOT NULL,
    [FileType]           VARCHAR (255)    NOT NULL,
    [FileExtension]      VARCHAR (255)    NOT NULL,
    [FileContent]        VARBINARY (MAX)  NOT NULL,
    [FileUploadedDate]   DATETIME         NOT NULL,
    [FileUploadedBy]     INT              NULL,
    [CompanyID]          INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO

