CREATE TABLE [dbo].[CandidatePreferedLocationTxn] (
    [CandidatePreferedLocationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateJobLocationID]         INT              NOT NULL,
    [CandidateID]                    INT              NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidatePreferedLocationTxn] PRIMARY KEY CLUSTERED ([CandidatePreferedLocationTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

