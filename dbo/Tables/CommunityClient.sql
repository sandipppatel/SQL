CREATE TABLE [dbo].[CommunityClient] (
    [CommunityClientID]      INT              IDENTITY (1, 1) NOT NULL,
    [CommunityClientName]    VARCHAR (50)     NOT NULL,
    [ClientID]               INT              NOT NULL,
    [DomainName]             VARCHAR (50)     NOT NULL,
    [IsActive]               BIT              CONSTRAINT [DF_CommunityClient_IsActive] DEFAULT ((1)) NOT NULL,
    [SiteURL]                VARCHAR (50)     NULL,
    [IsPrivate]              BIT              CONSTRAINT [DF_CommunityClient_IsPrivate] DEFAULT ((0)) NULL,
    [CommunityPackageTypeID] INT              CONSTRAINT [DF_CommunityClient_CommunityPackageTypeID] DEFAULT ((1)) NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityClient] PRIMARY KEY CLUSTERED ([CommunityClientID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityClient_CommunityPackageType] FOREIGN KEY ([CommunityPackageTypeID]) REFERENCES [dbo].[CommunityPackageType] ([CommunityPackageTypeID])
);


GO

