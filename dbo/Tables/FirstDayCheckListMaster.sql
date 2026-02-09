CREATE TABLE [dbo].[FirstDayCheckListMaster] (
    [FirstDayCheckListID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstDayTabID]       INT              NULL,
    [CandidateID]         INT              NULL,
    [CommunityClientID]   INT              NULL,
    [CommunityMemberID]   INT              NULL,
    [CreatedDate]         DATETIME         NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [Description]         VARCHAR (512)    NULL,
    [IsActive]            BIT              CONSTRAINT [DF_FirstDayCheckListMaster_IsActive] DEFAULT ((1)) NULL,
    [CreatedBy]           INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FirstDayCheckListMaster] PRIMARY KEY CLUSTERED ([FirstDayCheckListID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_FirstDayCheckListMaster_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_FirstDayCheckListMaster_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_FirstDayCheckListMaster_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_FirstDayCheckListMaster_CommunityMemberMaster1] FOREIGN KEY ([ModifiedBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_FirstDayCheckListMaster_CommunityMemberMaster3] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_FirstDayCheckListMaster_FirstDayTabMaster] FOREIGN KEY ([FirstDayTabID]) REFERENCES [dbo].[FirstDayTabMaster] ([FirstDayTabID])
);


GO

