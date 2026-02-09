CREATE TABLE [dbo].[CandidateChangeEmailTxn] (
    [CandidateChangeEmailTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]               INT              NOT NULL,
    [CreatedBy]                 INT              NULL,
    [CreatedDate]               DATETIME         DEFAULT (getdate()) NULL,
    [VerificationCode]          INT              NULL,
    [OldEmail]                  NVARCHAR (255)   NOT NULL,
    [NewEmail]                  NVARCHAR (255)   NOT NULL,
    [IsVerified]                INT              DEFAULT ((0)) NULL,
    [CodeExpiryDate]            DATETIME         DEFAULT (getdate()) NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateChangeEmailTxn] PRIMARY KEY CLUSTERED ([CandidateChangeEmailTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateChangeEmailTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

