CREATE TABLE [dbo].[CommunityMemberSessionTxn] (
    [CommunityMemberSessionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]           INT              NOT NULL,
    [SessionID]                   VARCHAR (200)    NOT NULL,
    [LoginTime]                   DATETIME         NULL,
    [LogoutTime]                  DATETIME         NULL,
    [LogoutBySessionID]           VARCHAR (200)    NULL,
    [LoginBrowserDetail]          VARCHAR (500)    NULL,
    [LogoutBrowserDetail]         VARCHAR (500)    NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberSessionTxn] PRIMARY KEY CLUSTERED ([CommunityMemberSessionTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

