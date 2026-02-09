CREATE TABLE [dbo].[LogEmailSentBySvr] (
    [LogEmailSentBySvrID] INT              IDENTITY (1, 1) NOT NULL,
    [FromEmailID]         INT              NULL,
    [EmailTo]             VARCHAR (MAX)    NULL,
    [EmailCC]             VARCHAR (500)    NULL,
    [EmailBCC]            VARCHAR (500)    NULL,
    [EmailSubject]        VARCHAR (MAX)    NULL,
    [EmailBody]           VARCHAR (MAX)    NULL,
    [EmailSentDate]       DATETIME         CONSTRAINT [DF__LogEmailSentBySvr__Email__3A179ED3] DEFAULT (getdate()) NULL,
    [EmailSentTypeID]     INT              NULL,
    [UserID]              INT              NOT NULL,
    [CompanyID]           INT              NULL,
    [UserTypeID]          TINYINT          NOT NULL,
    [IsSecureEmail]       BIT              CONSTRAINT [DF__LogEmailS__IsSec__0E1DAF15] DEFAULT ((0)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__LogEmailSentBySvr__C7A933C14A45FA20] PRIMARY KEY CLUSTERED ([LogEmailSentBySvrID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_LogEmailSentBySvr_EmailsenttypeMaster] FOREIGN KEY ([EmailSentTypeID]) REFERENCES [dbo].[EmailSentTypeMaster] ([EmailSentTypeID]),
    CONSTRAINT [FK_LogEmailSentBySvr_FromemailMaster] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID])
);


GO

