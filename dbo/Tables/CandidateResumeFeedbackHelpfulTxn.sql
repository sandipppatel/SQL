CREATE TABLE [dbo].[CandidateResumeFeedbackHelpfulTxn] (
    [FeedbackHelpfulID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]       INT              NULL,
    [RequirementID]     INT              NULL,
    [UserID]            INT              NULL,
    [IsFeedbackHelpful] INT              NULL,
    [ResumeFeedback]    VARCHAR (50)     NULL,
    [FeedbackComments]  NVARCHAR (255)   NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [UpdatedDate]       DATETIME         NOT NULL,
    [CreatedBy]         INT              NULL,
    [UpdatedBy]         INT              NULL,
    [TabId]             INT              NULL,
    [ActionId]          INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateResumeFeedbackHelpfulTxn] PRIMARY KEY CLUSTERED ([FeedbackHelpfulID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_CandidateResumeFeedbackHelpfulTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateResumeFeedbackHelpfulTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

