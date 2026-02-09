CREATE TABLE [dbo].[ProgramTeamTxn] (
    [ProgramTeamTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]           INT              NOT NULL,
    [ClientID]         INT              NOT NULL,
    [CreatedBy]        INT              NULL,
    [CreatedDate]      DATETIME         NULL,
    [ModifiedBy]       INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProgramTeamTxnID] PRIMARY KEY CLUSTERED ([ProgramTeamTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ProgramTeamTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

