CREATE TABLE [dbo].[UserSocialSite] (
    [UserSocialSiteId] INT              IDENTITY (1, 1) NOT NULL,
    [SocialSiteId]     INT              NOT NULL,
    [ProfileUrl]       VARCHAR (250)    NULL,
    [UserId]           INT              NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserSocialSite] PRIMARY KEY CLUSTERED ([UserSocialSiteId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserSocialSite_SocialSiteMaster] FOREIGN KEY ([SocialSiteId]) REFERENCES [dbo].[SocialSiteMaster] ([SocialSiteId]),
    CONSTRAINT [fk_UserSocialSite_UserMaster] FOREIGN KEY ([UserId]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

