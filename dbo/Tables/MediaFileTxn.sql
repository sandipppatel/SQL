CREATE TABLE [dbo].[MediaFileTxn] (
    [MediaFileTxnID]   INT              IDENTITY (1, 1) NOT NULL,
    [MediaMasterID]    INT              NOT NULL,
    [FileName]         VARCHAR (255)    NOT NULL,
    [FileType]         VARCHAR (255)    NOT NULL,
    [FileExtension]    VARCHAR (255)    NOT NULL,
    [FileContent]      VARBINARY (MAX)  NULL,
    [YouTubeURL]       NVARCHAR (2000)  NULL,
    [FileUploadedDate] DATETIME         CONSTRAINT [DF_MediaFileTxn_FileUploadedDate] DEFAULT (getdate()) NOT NULL,
    [IsActive]         BIT              CONSTRAINT [DF_MediaFileTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MediaFileTxn] PRIMARY KEY CLUSTERED ([MediaFileTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

