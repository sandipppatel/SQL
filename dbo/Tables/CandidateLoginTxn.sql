CREATE TABLE [dbo].[CandidateLoginTxn] (
    [CandidateLoginTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]         INT              NOT NULL,
    [LoginTimeStamp]      DATETIME         NULL,
    [LogoutTimeStamp]     DATETIME         NULL,
    [IPAddress]           VARCHAR (50)     NULL,
    [UserAgent]           VARCHAR (50)     NULL,
    [LoginStatus]         VARCHAR (50)     NULL,
    [CompanyID]           INT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateLoginTxn] PRIMARY KEY CLUSTERED ([CandidateLoginTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

