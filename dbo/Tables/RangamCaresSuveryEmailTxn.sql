CREATE TABLE [dbo].[RangamCaresSuveryEmailTxn] (
    [RangamCaresSurveyEmailTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CaseMasterID]                INT              NULL,
    [EmailToCandidateID]          INT              NULL,
    [CompanyID]                   TINYINT          NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RangamCaresEmailTxn] PRIMARY KEY CLUSTERED ([RangamCaresSurveyEmailTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RangamCaresEmailTxn_EmailToCandidate] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]),
    CONSTRAINT [FK_RangamCaresEmailTxn_RCCaseMaster] FOREIGN KEY ([CaseMasterID]) REFERENCES [dbo].[RCCaseMaster] ([CaseMasterID])
);


GO

