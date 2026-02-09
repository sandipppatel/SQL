CREATE TABLE [dbo].[CandidateSignatureTxn] (
    [CandidateSignatureID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]          INT              NOT NULL,
    [Signature]            IMAGE            NULL,
    [IsUseForTimesheet]    BIT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateSignatureTxn] PRIMARY KEY CLUSTERED ([CandidateSignatureID] ASC) WITH (FILLFACTOR = 90)
);


GO

