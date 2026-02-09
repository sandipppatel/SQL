CREATE TABLE [dbo].[CandidateCompanyTxn] (
    [CandidateCompanyTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateCompanyID]    INT              NOT NULL,
    [StatusID]              INT              NOT NULL,
    [ApproveDeclineBy]      INT              NULL,
    [ApproveDeclineDate]    DATETIME         NULL,
    [Description]           VARCHAR (255)    NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__Candidat__44F05C2389107DCD] PRIMARY KEY CLUSTERED ([CandidateCompanyTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK__Candidate__Candi__4631C218] FOREIGN KEY ([CandidateCompanyID]) REFERENCES [dbo].[CandidateCompanyMaster] ([CandidateCompanyID])
);


GO

