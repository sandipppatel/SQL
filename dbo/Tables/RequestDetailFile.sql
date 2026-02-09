CREATE TABLE [dbo].[RequestDetailFile] (
    [RequestDetailFileID] INT              IDENTITY (1, 1) NOT NULL,
    [RequestDetailID]     INT              NOT NULL,
    [File]                VARBINARY (MAX)  NOT NULL,
    [FileName]            VARCHAR (255)    NOT NULL,
    [UploadDate]          DATETIME         NOT NULL,
    [UploadedBy]          INT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequestDetailFile] PRIMARY KEY CLUSTERED ([RequestDetailFileID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequestDetailFile_RequestDetail] FOREIGN KEY ([RequestDetailID]) REFERENCES [dbo].[RequestDetail] ([RequestDetailID])
);


GO

