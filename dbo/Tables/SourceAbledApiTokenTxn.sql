CREATE TABLE [dbo].[SourceAbledApiTokenTxn] (
    [SourceAbledApiTokenTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [Email]                    VARCHAR (255)    NOT NULL,
    [Token]                    NVARCHAR (MAX)   NOT NULL,
    [UserType]                 INT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]              DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SourceAbledApiTokenTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

