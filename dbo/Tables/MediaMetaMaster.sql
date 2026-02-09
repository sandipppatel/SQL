CREATE TABLE [dbo].[MediaMetaMaster] (
    [MediaMetaMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [MediaMasterID]     INT              NOT NULL,
    [MetaKeywords]      VARCHAR (2000)   NULL,
    [MetaDescription]   VARCHAR (2000)   NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MediaMetaMaster] PRIMARY KEY CLUSTERED ([MediaMetaMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

