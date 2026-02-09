CREATE TABLE [dbo].[CandidateSubscribeLog] (
    [CandidateSubscribeLogID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]             INT              NOT NULL,
    [Date]                    DATETIME         NULL,
    [CompanyID]               TINYINT          NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateSubscribeLog] PRIMARY KEY CLUSTERED ([CandidateSubscribeLogID] ASC) WITH (FILLFACTOR = 90)
);


GO

