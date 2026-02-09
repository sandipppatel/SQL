CREATE TABLE [dbo].[SubmissionResume] (
    [ResumeID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]   INT              NOT NULL,
    [FileName]      VARCHAR (300)    NULL,
    [FileExtension] VARCHAR (10)     NULL,
    [FileType]      VARCHAR (255)    NULL,
    [FileContent]   VARBINARY (MAX)  NOT NULL,
    [CreatedBy]     INT              NULL,
    [CreatedDate]   DATETIME         DEFAULT (getdate()) NULL,
    [ModifiedBy]    INT              NULL,
    [ModifiedDate]  DATETIME         NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_SubmissionResume_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsActive]      BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionResume] PRIMARY KEY CLUSTERED ([ResumeID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SubmissionResume_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SubmissionResume_CandidateID]
    ON [dbo].[SubmissionResume]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

