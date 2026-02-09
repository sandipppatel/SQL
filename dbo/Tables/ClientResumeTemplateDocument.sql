CREATE TABLE [dbo].[ClientResumeTemplateDocument] (
    [ClientResumeTemplateID] INT              IDENTITY (1, 1) NOT NULL,
    [FileDocument]           VARBINARY (MAX)  NOT NULL,
    [FileType]               VARCHAR (255)    NOT NULL,
    [FileExtension]          VARCHAR (10)     NOT NULL,
    [FileName]               VARCHAR (300)    NOT NULL,
    [ClientID]               INT              NOT NULL,
    [CreatedBy]              INT              NULL,
    [CreatedDate]            DATETIME         CONSTRAINT [DF_ClientResumeTemplateDocument_CreatedDate] DEFAULT (getdate()) NULL,
    [ModifiedBy]             INT              NULL,
    [ModifiedDate]           DATETIME         NULL,
    [IsActive]               BIT              NOT NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_ClientResumeTemplateDocument_CompanyID] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientResumeTemplateDocument] PRIMARY KEY CLUSTERED ([ClientResumeTemplateID] ASC) WITH (FILLFACTOR = 90)
);


GO

