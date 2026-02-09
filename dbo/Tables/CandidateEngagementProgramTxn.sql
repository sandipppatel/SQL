CREATE TABLE [dbo].[CandidateEngagementProgramTxn] (
    [CandidateEngagementProgramTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateEngagementProgramID]    INT              NOT NULL,
    [CompanyEngagementProgramID]      INT              NOT NULL,
    [EngagementProgramGroupID]        INT              NOT NULL,
    [EngagementProgramCohortID]       INT              NOT NULL,
    [UpdatedBy]                       INT              NOT NULL,
    [UpdatedDate]                     DATETIME         NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEngagementProgramTxn] PRIMARY KEY CLUSTERED ([CandidateEngagementProgramTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

