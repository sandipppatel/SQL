CREATE TABLE [dbo].[FeedbackFromCandidate] (
    [CandidateFeedbackID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateFeedbackDescription] VARCHAR (MAX)    NULL,
    [InterviewID]                  INT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_FeedbackFromCandidate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FeedbackFromCandidate] PRIMARY KEY CLUSTERED ([CandidateFeedbackID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_FeedbackFromCandidate_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_FeedbackFromCandidate_InterviewID]
    ON [dbo].[FeedbackFromCandidate]([InterviewID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

