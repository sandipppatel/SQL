CREATE TABLE [dbo].[CandidateRangamworksTxn] (
    [CandidateID] INT      NOT NULL,
    [CompanyID]   INT      NOT NULL,
    [CreatedDate] DATETIME DEFAULT (getdate()) NOT NULL,
    PRIMARY KEY CLUSTERED ([CandidateID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateRangamworksTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

