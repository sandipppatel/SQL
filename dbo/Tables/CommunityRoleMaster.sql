CREATE TABLE [dbo].[CommunityRoleMaster] (
    [CommunityRoleID]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityRoleText] VARCHAR (50)     NOT NULL,
    [Description]       VARCHAR (1000)   NULL,
    [IsActive]          BIT              CONSTRAINT [DF_CommunityRoleMaster_IsActive] DEFAULT ((0)) NOT NULL,
    [IsDefault]         BIT              CONSTRAINT [DF_CommunityRoleMaster_IsDefault] DEFAULT ((0)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityRoleMaster] PRIMARY KEY CLUSTERED ([CommunityRoleID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

