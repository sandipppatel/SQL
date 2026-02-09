CREATE TABLE [dbo].[CaseManagementRequestDetailFile] (
    [RequestDetailFileID] INT             IDENTITY (1, 1) NOT NULL,
    [RequestDetailID]     INT             NOT NULL,
    [File]                VARBINARY (MAX) NOT NULL,
    [FileName]            VARCHAR (255)   NOT NULL,
    [UploadDate]          DATETIME        NOT NULL,
    [UploadedBy]          INT             NOT NULL,
    CONSTRAINT [PK_CaseManagementRequestDetailFile] PRIMARY KEY CLUSTERED ([RequestDetailFileID] ASC) WITH (FILLFACTOR = 90)
);


GO

