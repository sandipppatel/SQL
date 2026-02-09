CREATE TABLE [dbo].[CandidateVeteranServeTxn] (
    [CandidateVeteranServeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                INT              NOT NULL,
    [VeteranServeID]             INT              NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateVeteranServeTxn] PRIMARY KEY CLUSTERED ([CandidateVeteranServeTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateVeteranServeTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateVeteranServeTxn_VeteranServeMaster] FOREIGN KEY ([VeteranServeID]) REFERENCES [dbo].[VeteranServeMaster] ([VeteranServeID])
);


GO

