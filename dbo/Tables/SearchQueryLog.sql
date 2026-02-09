CREATE TABLE [dbo].[SearchQueryLog] (
    [SearchQueryLogId] INT              IDENTITY (1, 1) NOT NULL,
    [StoredProcName]   VARCHAR (200)    NOT NULL,
    [SearchString]     VARCHAR (4000)   NOT NULL,
    [TimeStamp]        DATETIME         CONSTRAINT [DF_SearchQueryLog_TimeStamp] DEFAULT (getdate()) NOT NULL,
    [UserID]           INT              NOT NULL,
    [ComplationDate]   DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SearchQueryLog] PRIMARY KEY CLUSTERED ([SearchQueryLogId] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

