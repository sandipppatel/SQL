CREATE TABLE [dbo].[CandidateProfileStatusTxn] (
    [CandidateProfileStatusTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                 INT              NULL,
    [CreateDate]                  DATETIME         NULL,
    [DeactivateReasonID]          INT              NULL,
    [Reason]                      NVARCHAR (MAX)   NULL,
    [StatusId]                    INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateProfileStatusTxnID] ASC) WITH (FILLFACTOR = 85)
);


GO

