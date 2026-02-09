CREATE TABLE [dbo].[CandidateResumeRequestTxn] (
    [CandidateResumeRequestTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                 INT              NOT NULL,
    [AskResumeDate]               DATETIME         NOT NULL,
    [IsActive]                    BIT              NOT NULL,
    [CreatedDate]                 DATETIME         NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [UpdatedDate]                 DATETIME         NULL,
    [UpdatedBy]                   INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateResumeRequestTxn] PRIMARY KEY CLUSTERED ([CandidateResumeRequestTxnID] ASC)
);


GO

