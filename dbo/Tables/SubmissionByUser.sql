CREATE TABLE [dbo].[SubmissionByUser] (
    [SubmissionByUserID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserId]             INT              NOT NULL,
    [submissionId]       INT              NOT NULL,
    [SubmissionDate]     DATETIME         DEFAULT (getdate()) NOT NULL,
    [IsSubmitted]        BIT              DEFAULT ((0)) NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_SubmissionByUser_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionByUser] PRIMARY KEY CLUSTERED ([SubmissionByUserID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SubmissionByUser_UserMaster] FOREIGN KEY ([UserId]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_SubmissionMaster_UserMaster] FOREIGN KEY ([submissionId]) REFERENCES [dbo].[SubmissionMaster] ([SubmissionID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SubmissionByUser_submissionId]
    ON [dbo].[SubmissionByUser]([submissionId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_UserId]
    ON [dbo].[SubmissionByUser]([UserId] ASC)
    INCLUDE([submissionId]) WITH (FILLFACTOR = 85, PAD_INDEX = ON);


GO

