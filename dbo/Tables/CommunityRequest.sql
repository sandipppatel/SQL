CREATE TABLE [dbo].[CommunityRequest] (
    [CommunityRequestID]     INT              IDENTITY (1, 1) NOT NULL,
    [CommunityRequestTypeID] INT              NOT NULL,
    [RequestedBy]            INT              NULL,
    [RequestedDate]          DATETIME         NOT NULL,
    [Description]            VARCHAR (1000)   NULL,
    [IsApprove]              BIT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    [CommunityGroupID]       INT              NULL,
    [ActionTakenBy]          INT              NULL,
    [ActionTakenDate]        DATETIME         CONSTRAINT [DF__Community__Actio__728C39E7] DEFAULT (getdate()) NULL,
    CONSTRAINT [PK_CommunityRequest] PRIMARY KEY CLUSTERED ([CommunityRequestID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityRequest_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    CONSTRAINT [FK_CommunityRequest_CommunityMemberMAster_ActionTakenBy] FOREIGN KEY ([ActionTakenBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityRequest_CommunityRequestType] FOREIGN KEY ([CommunityRequestTypeID]) REFERENCES [dbo].[CommunityRequestType] ([CommunityRequestTypeID])
);


GO

