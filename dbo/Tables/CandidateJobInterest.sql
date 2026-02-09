CREATE TABLE [dbo].[CandidateJobInterest] (
    [CandidateJobInterestID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]            INT              NULL,
    [JobInterests]           VARCHAR (1000)   NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobInterest] PRIMARY KEY CLUSTERED ([CandidateJobInterestID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateJobInterest_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

