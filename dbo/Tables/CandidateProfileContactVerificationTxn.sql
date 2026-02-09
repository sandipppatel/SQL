CREATE TABLE [dbo].[CandidateProfileContactVerificationTxn] (
    [CandidateProfileContactVerificationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                              INT              NULL,
    [IsEmailVerified]                          BIT              NULL,
    [EmailVerificationCreatedDate]             DATETIME         NULL,
    [EmailVerificationModifiedDate]            DATETIME         NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateProfileContactVerificationTxnID] ASC) WITH (FILLFACTOR = 85)
);


GO

