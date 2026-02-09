CREATE TABLE [dbo].[CandidateCurrentFieldOfWorkTxn] (
    [CandidateCurrentFieldOfWorkTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateEmployementID]           INT              NOT NULL,
    [WorkFieldID]                      TINYINT          NULL,
    [OtherCurrentFieldOfWork]          VARCHAR (500)    NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateCurrentFieldOfWorkTxn] PRIMARY KEY CLUSTERED ([CandidateCurrentFieldOfWorkTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

