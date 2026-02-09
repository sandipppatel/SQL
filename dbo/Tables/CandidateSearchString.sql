CREATE TABLE [dbo].[CandidateSearchString] (
    [CandidateSearchStringID] INT              IDENTITY (1, 1) NOT NULL,
    [SearchString]            VARCHAR (MAX)    NULL,
    [CandidateID]             INT              NULL,
    [UserID]                  INT              NULL,
    [CreatedDate]             DATETIME         NULL,
    [CompanyID]               TINYINT          NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateSearchString] PRIMARY KEY CLUSTERED ([CandidateSearchStringID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID]
    ON [dbo].[CandidateSearchString]([CandidateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

