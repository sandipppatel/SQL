CREATE TABLE [dbo].[SkillGridTxn] (
    [SkillGridID]                          INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID] INT              NOT NULL,
    [Skill]                                VARCHAR (200)    NOT NULL,
    [SkillDuration]                        VARCHAR (200)    NULL,
    [SkillUsed]                            VARCHAR (200)    NULL,
    [CompanyID]                            TINYINT          NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillGridTxn] PRIMARY KEY CLUSTERED ([SkillGridID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SkillGridTxn_SubmissionConfirmationChecklistTxn] FOREIGN KEY ([SubmissionConfirmationChecklistTxnID]) REFERENCES [dbo].[SubmissionConfirmationChecklistTxn] ([SubmissionConfirmationChecklistTxnID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SkillGridTxn_SubmissionConfirmationChecklistTxnID]
    ON [dbo].[SkillGridTxn]([SubmissionConfirmationChecklistTxnID] ASC)
    INCLUDE([SkillGridID], [Skill], [SkillDuration], [SkillUsed]) WITH (FILLFACTOR = 90);


GO

