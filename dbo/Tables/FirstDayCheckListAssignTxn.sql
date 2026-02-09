CREATE TABLE [dbo].[FirstDayCheckListAssignTxn] (
    [FirstDayCheckListAssignID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstDayCheckListID]       INT              NULL,
    [CommunityMemberID]         INT              NULL,
    [CandidateID]               INT              NULL,
    [Answer]                    INT              NULL,
    [AssignBy]                  INT              NULL,
    [CommunityClientID]         INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FirstDayCheckListAssignTxn] PRIMARY KEY CLUSTERED ([FirstDayCheckListAssignID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_FirstDayCheckListAssignTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_FirstDayCheckListAssignTxn_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_FirstDayCheckListAssignTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_FirstDayCheckListAssignTxn_CommunityMemberMaster1] FOREIGN KEY ([AssignBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_FirstDayCheckListAssignTxn_FirstDayCheckListMaster] FOREIGN KEY ([FirstDayCheckListID]) REFERENCES [dbo].[FirstDayCheckListMaster] ([FirstDayCheckListID])
);


GO

