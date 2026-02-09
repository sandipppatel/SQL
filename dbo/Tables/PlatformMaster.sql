CREATE TABLE [dbo].[PlatformMaster] (
    [PlatformId]   INT              IDENTITY (1, 1) NOT NULL,
    [PlatformName] VARCHAR (200)    NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([PlatformId] ASC) WITH (FILLFACTOR = 90)
);


GO

