CREATE TABLE [dbo].[CommunityRequestDetail] (
    [CommunityRequestDetailID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityRequestID]       INT              NOT NULL,
    [CommunityJobTitleID]      INT              NULL,
    [CommunityJobTitleName]    VARCHAR (150)    NULL,
    [CommunityLocationID]      INT              NULL,
    [Duration]                 VARCHAR (20)     NULL,
    [MentorId]                 INT              NULL,
    [JobTypeID]                INT              NULL,
    [CategoryID]               INT              NULL,
    [IsNeurodiversity]         BIT              NULL,
    [ManagedBy]                INT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    [IsRequestCancel]          BIT              NULL,
    CONSTRAINT [PK_CommunityRequestDetail] PRIMARY KEY CLUSTERED ([CommunityRequestDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityRequestDetail_CommunityRequest] FOREIGN KEY ([CommunityRequestID]) REFERENCES [dbo].[CommunityRequest] ([CommunityRequestID])
);


GO

