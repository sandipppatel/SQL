CREATE TABLE [dbo].[CandidateFieldOfWorkToExploreTxn] (
    [CandidateFieldOfWorkToExploreTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateEmployementID]             INT              NOT NULL,
    [WorkFieldID]                        TINYINT          NULL,
    [OtherExploreYourFieldOfWork]        VARCHAR (100)    NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateFieldOfWorkToExploreTxn] PRIMARY KEY CLUSTERED ([CandidateFieldOfWorkToExploreTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

