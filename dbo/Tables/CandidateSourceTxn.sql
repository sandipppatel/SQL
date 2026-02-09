CREATE TABLE [dbo].[CandidateSourceTxn] (
    [CandidateSourceTxnID]    INT              IDENTITY (1, 1) NOT NULL,
    [CandidateSourceMasterID] INT              NOT NULL,
    [SourceText]              VARCHAR (100)    NOT NULL,
    [CreatedBy]               INT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]             DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [IsActive]                BIT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateSourceTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateSourceMasterID]) REFERENCES [dbo].[CandidateSourceMaster] ([CandidateSourceMasterID])
);


GO

