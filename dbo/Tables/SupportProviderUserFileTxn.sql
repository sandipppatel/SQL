CREATE TABLE [dbo].[SupportProviderUserFileTxn] (
    [UserFileTxnID]  INT              IDENTITY (1, 1) NOT NULL,
    [FileID]         INT              NOT NULL,
    [AssignedUserID] INT              NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderUserFileTxn] PRIMARY KEY CLUSTERED ([UserFileTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderUserFileTxn_SupportProviderCandidateUpload] FOREIGN KEY ([FileID]) REFERENCES [dbo].[SupportProviderCandidateUpload] ([FileID]),
    CONSTRAINT [FK_SupportProviderUserFileTxn_UserMaster] FOREIGN KEY ([AssignedUserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

