CREATE TABLE [dbo].[CandidateSessionTxn] (
    [CandidateSessionID]  INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]         INT              NOT NULL,
    [SessionID]           VARCHAR (200)    NOT NULL,
    [LoginTime]           DATETIME         NULL,
    [LogoutTime]          DATETIME         NULL,
    [LogoutBySessionID]   VARCHAR (200)    NULL,
    [LoginBrowserDetail]  VARCHAR (500)    NULL,
    [LogoutBrowserDetail] VARCHAR (500)    NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateSessionTxn] PRIMARY KEY CLUSTERED ([CandidateSessionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateSessionTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

