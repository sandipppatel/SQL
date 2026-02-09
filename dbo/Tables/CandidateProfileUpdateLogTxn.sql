CREATE TABLE [dbo].[CandidateProfileUpdateLogTxn] (
    [CandidateProfileUpdateLogtxtID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                    INT              NULL,
    [ModifiedDate]                   DATETIME         NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateProfileUpdateLogTxn] PRIMARY KEY CLUSTERED ([CandidateProfileUpdateLogtxtID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

