CREATE TABLE [dbo].[CandidateSurveyCaseMasterTxn] (
    [CandidateSurveyCaseMasterTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateSurveyTxnID]           INT              NOT NULL,
    [UserID]                         INT              NULL,
    [CaseMasterID]                   INT              NULL,
    [ISSurveyType]                   INT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateSurveyCaseMasterTxn] PRIMARY KEY CLUSTERED ([CandidateSurveyCaseMasterTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateSurveyCaseMasterTxn_CandidateSurveyTxn] FOREIGN KEY ([CandidateSurveyTxnID]) REFERENCES [dbo].[CandidateSurveyTxn] ([CandidateSurveyTxnID]),
    CONSTRAINT [FK_CandidateSurveyCaseMasterTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateSurveyCaseMasterTxn_UserID]
    ON [dbo].[CandidateSurveyCaseMasterTxn]([UserID] ASC)
    INCLUDE([CandidateSurveyTxnID]) WITH (FILLFACTOR = 85);


GO

