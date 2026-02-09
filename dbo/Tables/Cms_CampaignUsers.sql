CREATE TABLE [dbo].[Cms_CampaignUsers] (
    [UserId]       INT            IDENTITY (1, 1) NOT NULL,
    [Username]     NVARCHAR (100) NULL,
    [PasswordHash] NVARCHAR (255) NULL,
    [RoleId]       INT            NULL,
    [Email]        NVARCHAR (255) NULL,
    [IsActive]     BIT            DEFAULT ((1)) NULL,
    [CreatedAt]    DATETIME       DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([UserId] ASC),
    FOREIGN KEY ([RoleId]) REFERENCES [dbo].[Cms_CampaignRoles] ([RoleId])
);


GO

