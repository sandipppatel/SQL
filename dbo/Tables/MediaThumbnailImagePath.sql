CREATE TABLE [dbo].[MediaThumbnailImagePath] (
    [MediaThumbnailImagePathID] INT              IDENTITY (1, 1) NOT NULL,
    [MediaMasterID]             INT              NOT NULL,
    [ThumbnailImagePath]        VARCHAR (250)    NULL,
    [CreatedDate]               DATETIME         NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MediaThumbnailImagePath] PRIMARY KEY CLUSTERED ([MediaThumbnailImagePathID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

