CREATE TABLE [dbo].[Replica_EmailToCandidate] (
    [EmailToCandidateID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FromEmailID]        INT              NULL,
    [EmailTo]            VARCHAR (MAX)    NULL,
    [EmailSubject]       VARCHAR (MAX)    NULL,
    [EmailBody]          NVARCHAR (MAX)   NULL,
    [EmailSentDate]      DATETIME         NULL,
    [EmailSentTypeID]    INT              NULL,
    [RequirementID]      INT              NULL,
    [UserID]             INT              NOT NULL,
    [IsMailSent]         BIT              CONSTRAINT [DF_Replica_EmailToCandidate_IsMailSent] DEFAULT ((0)) NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_Replica_EmailToCandidate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [UserTypeID]         INT              NULL,
    [MailAttempt]        INT              DEFAULT ((0)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_Replica_EmailToCandidate_FromemailMaster] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID]),
    CONSTRAINT [fk_Replica_EmailToCandidate_requirementID] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [fk_Replica_EmailToCandidate_UserID] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_Replica_EmailToCandidate_EmailToCandidateID_IsMailSent]
    ON [dbo].[Replica_EmailToCandidate]([IsMailSent] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_Replica_EmailToCandidate_IsMailSent]
    ON [dbo].[Replica_EmailToCandidate]([IsMailSent] ASC)
    INCLUDE([EmailToCandidateID], [EmailSentTypeID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

