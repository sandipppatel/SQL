CREATE TABLE [dbo].[EmailToCandidate] (
    [EmailToCandidateID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FromEmailID]        INT              NULL,
    [EmailTo]            VARCHAR (MAX)    NULL,
    [EmailSubject]       VARCHAR (MAX)    NULL,
    [EmailBody]          NVARCHAR (MAX)   NULL,
    [EmailSentDate]      DATETIME         DEFAULT (getdate()) NULL,
    [EmailSentTypeID]    INT              NULL,
    [RequirementID]      INT              NULL,
    [UserID]             INT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_EmailToCandidate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [UserTypeID]         TINYINT          NULL,
    [IsSecureEmail]      BIT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__EmailToC__C7A933C14A45FA20] PRIMARY KEY CLUSTERED ([EmailToCandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToCandidate_EmailsenttypeMaster] FOREIGN KEY ([EmailSentTypeID]) REFERENCES [dbo].[EmailSentTypeMaster] ([EmailSentTypeID]),
    CONSTRAINT [FK_EmailToCandidate_FromemailMaster] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID]),
    CONSTRAINT [fk_EmailToCandidate_requirementID] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [fk_EmailToCandidate_UserID] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailToCandidate_RequirementID_EmailSentTypeID]
    ON [dbo].[EmailToCandidate]([RequirementID] DESC, [EmailSentTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_EmailSentTypeID_UserID_EmailSentDate]
    ON [dbo].[EmailToCandidate]([EmailSentTypeID] ASC, [UserID] ASC, [EmailSentDate] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_EmailToCandidate_CompanyID_EmailSentDate_RequirementID]
    ON [dbo].[EmailToCandidate]([CompanyID] ASC, [EmailSentDate] ASC, [RequirementID] ASC)
    INCLUDE([EmailToCandidateID], [UserID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailToCandidate_EmailSentDate]
    ON [dbo].[EmailToCandidate]([EmailSentDate] ASC)
    INCLUDE([RequirementID], [UserID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_EmailToCandidate_EmailSentTypeID_CompanyID_EmailSentDate]
    ON [dbo].[EmailToCandidate]([EmailSentTypeID] ASC, [CompanyID] ASC, [EmailSentDate] ASC)
    INCLUDE([EmailToCandidateID], [RequirementID], [UserID]) WITH (FILLFACTOR = 85, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[EmailToCandidate]
    ([EmailTo] LANGUAGE 1033, [EmailSubject] LANGUAGE 1033, [EmailBody] LANGUAGE 1033)
    KEY INDEX [PK__EmailToC__C7A933C14A45FA20]
    ON ([EmailToCandidate], FILEGROUP [FG_SQLFullText]);


GO

