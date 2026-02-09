CREATE TABLE [dbo].[CommunityClientLogo] (
    [CommunityClientLogoID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityClientID]     INT              NOT NULL,
    [LogoImage]             VARBINARY (MAX)  NULL,
    [LogoName]              VARCHAR (255)    NULL,
    [Slogan]                VARCHAR (255)    NULL,
    [IsActive]              BIT              CONSTRAINT [DF_CommunityClientLogo_IsActive] DEFAULT ((0)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityClientLogo] PRIMARY KEY CLUSTERED ([CommunityClientLogoID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityClientLogo_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID])
);


GO

