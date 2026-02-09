CREATE TABLE [dbo].[RequirementCommunityTxn] (
    [RequirementCommunityTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]             INT              NOT NULL,
    [CommunityRequestID]        INT              NOT NULL,
    [JobStatusID]               INT              NOT NULL,
    [Comment]                   VARCHAR (1000)   NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementCommunityTxn] PRIMARY KEY CLUSTERED ([RequirementCommunityTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [PK_RequirementCommunityTxn_CommunityJobStatusMaster] FOREIGN KEY ([JobStatusID]) REFERENCES [dbo].[CommunityJobStatusMaster] ([JobStatusID]),
    CONSTRAINT [PK_RequirementCommunityTxn_CommunityRequest] FOREIGN KEY ([CommunityRequestID]) REFERENCES [dbo].[CommunityRequest] ([CommunityRequestID]),
    CONSTRAINT [PK_RequirementCommunityTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

