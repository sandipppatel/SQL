CREATE TABLE [dbo].[CandidateOtherDegreesTxn] (
    [CandidateOtherDegreesTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                INT              NOT NULL,
    [DegreeName]                 VARCHAR (1000)   NOT NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF_CandidateOtherDegreesTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]               DATETIME         NULL,
    [CreatedBy]                  INT              NOT NULL,
    [ModifiedBy]                 INT              NULL,
    [IsActive]                   BIT              DEFAULT ((1)) NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateOtherDegreesTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

