CREATE TABLE [dbo].[CommunityMemberTypeMaster] (
    [CommunityMemberTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberTypeText] VARCHAR (50)     NOT NULL,
    [CommunityAppImage]       VARBINARY (MAX)  NULL,
    [CommunityImageName]      VARCHAR (50)     NULL,
    [IsVisible]               BIT              CONSTRAINT [DF_CommunityMemberTypeMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberTypeMaster] PRIMARY KEY CLUSTERED ([CommunityMemberTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

