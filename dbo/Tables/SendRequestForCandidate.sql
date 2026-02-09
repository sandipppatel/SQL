CREATE TABLE [dbo].[SendRequestForCandidate] (
    [SendRequestForCandidateId] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]               INT              NOT NULL,
    [ActionTakenBy]             INT              NULL,
    [ActionTakenDate]           DATETIME         NULL,
    [IsApproved]                BIT              NULL,
    [RequestToUserID]           INT              NOT NULL,
    [RequestSentBy]             INT              NOT NULL,
    [RequestSentDate]           DATETIME         NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SendRequestForCandidate] PRIMARY KEY CLUSTERED ([SendRequestForCandidateId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SendRequestForCandidate_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

