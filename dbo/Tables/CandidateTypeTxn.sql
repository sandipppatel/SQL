CREATE TABLE [dbo].[CandidateTypeTxn] (
    [CandidateTypeTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateId]        INT              NOT NULL,
    [CandidateTypeId]    TINYINT          NOT NULL,
    [CandidateNotes]     VARCHAR (300)    NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateTypeTxn] PRIMARY KEY CLUSTERED ([CandidateTypeTxnId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateTypeTxn_CandidateMaster] FOREIGN KEY ([CandidateId]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateTypeTxn_CandidateTypeMaster] FOREIGN KEY ([CandidateTypeId]) REFERENCES [dbo].[CandidateTypeMaster] ([CandidateTypeId])
);


GO

