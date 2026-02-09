CREATE TABLE [dbo].[CandidateEngagementTrainingTxn] (
    [CandidateEngagementTrainingTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EngagementTrainingTypeID]         INT              NOT NULL,
    [CandidateID]                      INT              NOT NULL,
    [EngagementTrainingAssistantID]    INT              NOT NULL,
    [Duration]                         INT              NOT NULL,
    [TimeDurationID]                   INT              NOT NULL,
    [IsActive]                         BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                        INT              NOT NULL,
    [CreatedDate]                      DATETIME         NOT NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEngagementTrainingTxn] PRIMARY KEY CLUSTERED ([CandidateEngagementTrainingTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

