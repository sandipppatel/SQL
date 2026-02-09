CREATE TABLE [dbo].[CandidateTalentShowCaseHistory] (
    [CandidateTalentShowCaseHistoryId] INT           IDENTITY (1, 1) NOT NULL,
    [CandidateID]                      INT           NOT NULL,
    [TalentShowCaseReasonIDS]          VARCHAR (255) NOT NULL,
    [Comment]                          VARCHAR (MAX) NOT NULL,
    [CreatedDate]                      DATETIME      CONSTRAINT [DF__Candidate__Creat__6F6958C2] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                        INT           NOT NULL,
    CONSTRAINT [PK__Candidat__503710A558CD4F6D] PRIMARY KEY CLUSTERED ([CandidateTalentShowCaseHistoryId] ASC),
    CONSTRAINT [FK__Candidate__Candi__6E753489] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK__Candidate__Creat__705D7CFB] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

