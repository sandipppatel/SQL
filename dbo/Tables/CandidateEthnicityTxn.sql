CREATE TABLE [dbo].[CandidateEthnicityTxn] (
    [CandidateEthnicityTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]             INT              NOT NULL,
    [EthnicityID]             INT              NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEthnicityTxn] PRIMARY KEY CLUSTERED ([CandidateEthnicityTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

