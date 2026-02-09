CREATE TABLE [dbo].[RequirementDocument] (
    [RequirementDocumentID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]         INT              NOT NULL,
    [FileName]              VARCHAR (255)    NOT NULL,
    [FileType]              VARCHAR (255)    NOT NULL,
    [FileExtension]         VARCHAR (255)    NOT NULL,
    [FileContent]           VARBINARY (MAX)  NOT NULL,
    [FileUploadedDate]      DATETIME         NOT NULL,
    [FileUploadedBy]        INT              NOT NULL,
    [CompanyID]             INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementDocument] PRIMARY KEY CLUSTERED ([RequirementDocumentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

