CREATE TABLE [dbo].[CandiateOffBoardBeloging] (
    [CandidateOffBoardBelongingTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OffBoardingChecklistTxnID]       INT              NULL,
    [BelongingName]                   VARCHAR (50)     NULL,
    [CreatedDate]                     DATETIME         NULL,
    [CompanyID]                       TINYINT          NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandiateOffBoardBeloging] PRIMARY KEY CLUSTERED ([CandidateOffBoardBelongingTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

