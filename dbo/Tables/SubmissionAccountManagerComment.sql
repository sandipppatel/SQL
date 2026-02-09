CREATE TABLE [dbo].[SubmissionAccountManagerComment] (
    [SubmissionActMgrCommentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SubmissionID]              INT              NOT NULL,
    [AccountManagerComment]     VARCHAR (MAX)    NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_SubmissionAccountManagerComment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionAccountManagerComment] PRIMARY KEY CLUSTERED ([SubmissionActMgrCommentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SubmissionAccountManagerComment_SubmissionMaster] FOREIGN KEY ([SubmissionID]) REFERENCES [dbo].[SubmissionMaster] ([SubmissionID])
);


GO

