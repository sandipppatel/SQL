CREATE TABLE [dbo].[CandidateResumeFeedback] (
    [ResumeFeedbackID]  INT              IDENTITY (1, 1) NOT NULL,
    [ReasonForFeedback] NVARCHAR (100)   NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateResumeFeedback] PRIMARY KEY CLUSTERED ([ResumeFeedbackID] ASC) WITH (FILLFACTOR = 90)
);


GO

