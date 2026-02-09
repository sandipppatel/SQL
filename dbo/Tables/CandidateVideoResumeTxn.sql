CREATE TABLE [dbo].[CandidateVideoResumeTxn] (
    [CandidateVideoResumeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]               INT              NOT NULL,
    [VideoUrl]                  VARCHAR (500)    NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateVideoResumeTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

