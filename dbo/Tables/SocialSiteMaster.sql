CREATE TABLE [dbo].[SocialSiteMaster] (
    [SocialSiteId]   INT              IDENTITY (1, 1) NOT NULL,
    [SocialSiteName] VARCHAR (100)    NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SocialSiteMaster] PRIMARY KEY CLUSTERED ([SocialSiteId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

