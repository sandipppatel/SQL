CREATE TABLE [dbo].[CandidateEffectiveBillRateCommentTxn] (
    [CandidateEffectiveBillRateCommentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateEffectiveBillRateID]        INT              NOT NULL,
    [EffectiveBillRate]                   NUMERIC (9, 2)   NOT NULL,
    [EffectiveDate]                       DATETIME         NOT NULL,
    [Notes]                               VARCHAR (2000)   NULL,
    [CreatedBy]                           INT              NOT NULL,
    [CreatedDate]                         DATETIME         CONSTRAINT [DF_CandidateEffectiveBillRateCommentTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [IsStatus]                            INT              NULL,
    [CompanyID]                           TINYINT          CONSTRAINT [DF_CandidateEffectiveBillRateCommentTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [EffectivePayRate]                    NUMERIC (9, 2)   NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEffectiveBillRateCommentTxn] PRIMARY KEY CLUSTERED ([CandidateEffectiveBillRateCommentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateEffectiveBillRateCommentTxn_CandidateEffectiveBillRate] FOREIGN KEY ([CandidateEffectiveBillRateID]) REFERENCES [dbo].[CandidateEffectiveBillRate] ([CandidateEffectiveBillRateID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateEffectiveBillRateID]
    ON [dbo].[CandidateEffectiveBillRateCommentTxn]([CandidateEffectiveBillRateID] ASC)
    INCLUDE([EffectiveBillRate], [EffectiveDate], [CreatedDate]) WITH (FILLFACTOR = 90);


GO

