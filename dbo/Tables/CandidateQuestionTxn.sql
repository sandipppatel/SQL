CREATE TABLE [dbo].[CandidateQuestionTxn] (
    [CandidateQuestionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateQuestionID]    INT              NULL,
    [CandidateID]            INT              NULL,
    [SubmittedAnswer]        INT              NOT NULL,
    [SubmittedComment]       VARCHAR (1024)   NULL,
    [CreatedDate]            DATETIME         CONSTRAINT [DF__Candidate__Creat__501CEBAC] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]           DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__Candidat__56659BEB7F0FDE49] PRIMARY KEY CLUSTERED ([CandidateQuestionTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__Candidate__Candi__4E34A33A] FOREIGN KEY ([CandidateQuestionID]) REFERENCES [dbo].[CandidateQuestionMaster] ([CandidateQuestionID]),
    CONSTRAINT [FK__Candidate__Candi__4F28C773] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

