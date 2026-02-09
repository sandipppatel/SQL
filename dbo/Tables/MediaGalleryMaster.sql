CREATE TABLE [dbo].[MediaGalleryMaster] (
    [MediaGalleryMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [FileText]             VARCHAR (255)    NULL,
    [FileName]             VARCHAR (255)    NULL,
    [FileFullPath]         VARCHAR (2000)   NULL,
    [CreatedBy]            INT              NULL,
    [CreatedDate]          DATETIME         CONSTRAINT [DF_MediaGalleryMaster_CreatedDate] DEFAULT (getdate()) NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MediaGalleryMaster] PRIMARY KEY CLUSTERED ([MediaGalleryMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

