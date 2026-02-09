CREATE TABLE [dbo].[SecureMailServiceHistory] (
    [SecureMailServiceHistoryId] INT              IDENTITY (1, 1) NOT NULL,
    [EmailSentMasterId]          INT              NOT NULL,
    [LastRunTime]                DATETIME         NOT NULL,
    [StartTime]                  DATETIME         NOT NULL,
    [EndTime]                    DATETIME         NULL,
    [Status]                     VARCHAR (10)     NULL,
    [CompanyID]                  INT              DEFAULT ((1)) NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SecureMailServiceHistory] PRIMARY KEY CLUSTERED ([SecureMailServiceHistoryId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

