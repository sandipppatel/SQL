CREATE TABLE [dbo].[CandidateMostRecentFieldOfWorkTxn] (
    [CandidateMostRecentFieldOfWorkTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateEmployementID]              INT              NOT NULL,
    [WorkFieldID]                         TINYINT          NULL,
    [OtherMostRecentFieldWorkOrStudy]     VARCHAR (500)    NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateMostRecentFieldOfWorkTxn] PRIMARY KEY CLUSTERED ([CandidateMostRecentFieldOfWorkTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

