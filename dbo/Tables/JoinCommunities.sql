CREATE TABLE [dbo].[JoinCommunities] (
    [JoinCommunitiesId]   INT              IDENTITY (1, 1) NOT NULL,
    [SenderCommunityId]   INT              NOT NULL,
    [ReceiverCommunityId] INT              NOT NULL,
    [RequestedDateTime]   DATETIME         NOT NULL,
    [IsApproved]          BIT              CONSTRAINT [DF_JoinCommunities_IsApproved] DEFAULT ((0)) NOT NULL,
    [IsRejected]          BIT              CONSTRAINT [DF_JoinCommunities_IsRejected] DEFAULT ((0)) NOT NULL,
    [ReasonToReject]      VARCHAR (500)    NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JoinCommunities] PRIMARY KEY CLUSTERED ([JoinCommunitiesId] ASC) WITH (FILLFACTOR = 90)
);


GO

