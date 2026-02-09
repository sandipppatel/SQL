CREATE TABLE [dbo].[EventGalleryFileTxn] (
    [EventGalleryFileTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [MediaMasterID]         INT              NOT NULL,
    [FileName]              VARCHAR (255)    NULL,
    [FileType]              VARCHAR (255)    NULL,
    [FileExtension]         VARCHAR (255)    NULL,
    [FileContent]           VARBINARY (MAX)  NULL,
    [YouTubeURL]            NVARCHAR (2000)  NULL,
    [FileUploadedDate]      DATETIME         NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF_EventGalleryFileTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EventGalleryFileTxn] PRIMARY KEY CLUSTERED ([EventGalleryFileTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EventGalleryFileTxn_MediaMaster] FOREIGN KEY ([MediaMasterID]) REFERENCES [dbo].[MediaMaster] ([MediaMasterID])
);


GO

