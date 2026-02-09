CREATE TABLE [dbo].[CommunityInvitationTypeMaster] (
    [CommunityInvitationTypeId]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityInvitationTypeText] VARCHAR (100)    NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityInvitationTypeMaster] PRIMARY KEY CLUSTERED ([CommunityInvitationTypeId] ASC) WITH (FILLFACTOR = 90)
);


GO

