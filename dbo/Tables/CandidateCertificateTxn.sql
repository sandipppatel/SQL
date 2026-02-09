CREATE TABLE [dbo].[CandidateCertificateTxn] (
    [CandidateCertificateID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]            INT              NOT NULL,
    [FileName]               VARCHAR (100)    NOT NULL,
    [FileContent]            VARBINARY (MAX)  NOT NULL,
    [CreatedDate]            DATETIME         CONSTRAINT [DF_CandidateCertificateTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]           DATETIME         NULL,
    [CreatedBy]              INT              NOT NULL,
    [ModifiedBy]             INT              NULL,
    [IsActive]               BIT              DEFAULT ((1)) NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateCertificateID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

