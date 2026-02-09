CREATE TABLE [dbo].[SharedDocumentMaster] (
    [SharedDocumentd]        INT              NOT NULL,
    [SharedDocFileName]      VARCHAR (300)    NULL,
    [SharedDocFile]          VARBINARY (MAX)  NULL,
    [SharedDocFileExtension] NVARCHAR (10)    NULL,
    [SharedDocFileType]      VARCHAR (255)    NULL,
    [SharedDocUploadedby]    INT              NULL,
    [SharedDocCreationDate]  DATETIME         NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_SharedDocumentMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SharedDocumentMaster] PRIMARY KEY CLUSTERED ([SharedDocumentd] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

