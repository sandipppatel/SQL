CREATE TABLE [dbo].[CandidateVerificationLogTxn] (
    [CandidateVerificationLogTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateId]                   INT              NOT NULL,
    [IsVerified]                    BIT              CONSTRAINT [DF_CandidateVerificationLogTxn_IsVerified] DEFAULT ((0)) NOT NULL,
    [VerifiedDate]                  DATETIME         NOT NULL,
    [VerifiedBy]                    INT              NOT NULL,
    [CandidateTypeTxnId]            VARCHAR (100)    NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateVerificationLogTxn] PRIMARY KEY CLUSTERED ([CandidateVerificationLogTxnId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateVerificationLogTxn_CandidateMaster] FOREIGN KEY ([CandidateId]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

