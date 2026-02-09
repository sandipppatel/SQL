CREATE TABLE [dbo].[CommunityJoinRequest] (
    [CommunityJoinRequestId] INT              IDENTITY (1, 1) NOT NULL,
    [RequestCommunityId]     INT              NOT NULL,
    [CandidateId]            INT              NOT NULL,
    [RequestedDateTime]      DATETIME         NOT NULL,
    [ActionBy]               INT              NOT NULL,
    [IsApproved]             BIT              CONSTRAINT [DF_CommunityMemberJoinRequest_IsApproved] DEFAULT ((0)) NOT NULL,
    [IsRejected]             BIT              CONSTRAINT [DF_CommunityMemberJoinRequest_IsRejected] DEFAULT ((0)) NOT NULL,
    [ReasonToReject]         VARCHAR (500)    NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityJoinRequest] PRIMARY KEY CLUSTERED ([CommunityJoinRequestId] ASC) WITH (FILLFACTOR = 90)
);


GO

