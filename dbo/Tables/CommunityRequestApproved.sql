CREATE TABLE [dbo].[CommunityRequestApproved] (
    [CommunityRequestApprovedID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityRequestID]         INT              NULL,
    [ApprovedBy]                 INT              NULL,
    [ApprovedDate]               DATETIME         NULL,
    [Description]                VARCHAR (500)    NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityRequestApproved] PRIMARY KEY CLUSTERED ([CommunityRequestApprovedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityRequestApproved_CommunityRequest] FOREIGN KEY ([CommunityRequestID]) REFERENCES [dbo].[CommunityRequest] ([CommunityRequestID])
);


GO

