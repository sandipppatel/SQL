CREATE TABLE [dbo].[SubmissionComment] (
    [SubmissionCommentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SubmissionID]        INT              NOT NULL,
    [SubmissionComment]   VARCHAR (MAX)    NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_SubmissionComment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionComment] PRIMARY KEY CLUSTERED ([SubmissionCommentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SubmissionComment_SubmissionMaster] FOREIGN KEY ([SubmissionID]) REFERENCES [dbo].[SubmissionMaster] ([SubmissionID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_SubmissionComment_SubmissionID]
    ON [dbo].[SubmissionComment]([SubmissionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

