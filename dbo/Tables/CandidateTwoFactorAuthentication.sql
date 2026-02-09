CREATE TABLE [dbo].[CandidateTwoFactorAuthentication] (
    [CandidateTwoFactorAuthenticationID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                        INT              NOT NULL,
    [IsActivate]                         BIT              NULL,
    [IsUsingEmail]                       BIT              NULL,
    [IsUsingSMS]                         BIT              NULL,
    [Code]                               NVARCHAR (10)    NULL,
    [DateGeneratedUtc]                   DATETIME         NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CadidateTwoFactorAutheticationID] PRIMARY KEY CLUSTERED ([CandidateTwoFactorAuthenticationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CadidateTwoFactorAuthetication_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

