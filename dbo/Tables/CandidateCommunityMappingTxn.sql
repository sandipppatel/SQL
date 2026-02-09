CREATE TABLE [dbo].[CandidateCommunityMappingTxn] (
    [CandidateCommunityMappingID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]           INT              NOT NULL,
    [CandidateID]                 INT              NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    [TalentChannelID]             INT              NULL,
    CONSTRAINT [PK_CommunityMemberCandidateMapping_1] PRIMARY KEY CLUSTERED ([CandidateCommunityMappingID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberCandidateMapping_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CommunityMemberCandidateMapping_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

