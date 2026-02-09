CREATE TABLE [dbo].[EmailForWotcTxn] (
    [EmailWotctxnID] INT              IDENTITY (1, 1) NOT NULL,
    [InterviewID]    INT              NULL,
    [CandidateID]    INT              NULL,
    [RequirementID]  INT              NULL,
    [CreatedDate]    DATETIME         NULL,
    [CreatedBy]      INT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailForWotcTxn] PRIMARY KEY CLUSTERED ([EmailWotctxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

