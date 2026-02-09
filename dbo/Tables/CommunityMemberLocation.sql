CREATE TABLE [dbo].[CommunityMemberLocation] (
    [CommunityMemberLocationID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]         INT              NOT NULL,
    [CommunityLocationID]       INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    [ZIPCodeID]                 INT              NULL,
    [CountryID]                 INT              NULL,
    [CityID]                    INT              NULL,
    [StateID]                   INT              NULL,
    CONSTRAINT [PK_CommunityMemberLocation] PRIMARY KEY CLUSTERED ([CommunityMemberLocationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberLocation_CommunityLocationMaster] FOREIGN KEY ([CommunityLocationID]) REFERENCES [dbo].[CommunityLocationMaster] ([CommunityLocationID]),
    CONSTRAINT [FK_CommunityMemberLocation_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

