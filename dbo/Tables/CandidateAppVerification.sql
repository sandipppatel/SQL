CREATE TABLE [dbo].[CandidateAppVerification] (
    [CandidateAppVerificationId] INT              IDENTITY (1, 1) NOT NULL,
    [EmailCode]                  VARCHAR (10)     NOT NULL,
    [CandidateId]                INT              NULL,
    [IsVerify]                   BIT              NOT NULL,
    [VerificationDate]           DATETIME         NULL,
    [EntryDate]                  DATETIME         CONSTRAINT [DF__Candidate__Entry__5D26C3AB] DEFAULT (dateadd(minute,(30),getdate())) NOT NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_CandidateAppVerification_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [VerificationEmail]          VARCHAR (250)    NULL,
    [VerificationType]           TINYINT          CONSTRAINT [DF_CandidateAppVerification_VerificationType] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    [IsAcceptTermAndCondition]   BIT              NULL,
    CONSTRAINT [PK_ident_CandidateAppVerification] PRIMARY KEY CLUSTERED ([CandidateAppVerificationId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_CandidateAppVerification_CandidateMaster] FOREIGN KEY ([CandidateId]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1 -> Reset Password Verification and 2 -> Registration Verification', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'CandidateAppVerification', @level2type = N'COLUMN', @level2name = N'VerificationType';


GO

