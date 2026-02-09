CREATE TABLE [dbo].[CandidateReferenceEmail] (
    [CandidateRefEmailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]         INT              NOT NULL,
    [RefMailSentDate]     DATETIME         NOT NULL,
    [RefMailSentByUser]   INT              NOT NULL,
    [IsMailSent]          BIT              CONSTRAINT [DF_CandidateReferenceEmail_IsMailSent] DEFAULT ((0)) NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_CandidateReferenceEmail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateReferenceEmail] PRIMARY KEY CLUSTERED ([CandidateRefEmailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateReferenceEmail_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateReferenceEmail_UserMaster] FOREIGN KEY ([RefMailSentByUser]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

