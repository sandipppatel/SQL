CREATE TABLE [dbo].[MessageMasterTemp] (
    [MessageID]   INT              IDENTITY (1, 1) NOT NULL,
    [TitleName]   VARCHAR (250)    NOT NULL,
    [MessageText] VARCHAR (500)    NOT NULL,
    [MessageType] CHAR (1)         NOT NULL,
    [Date]        DATETIME         NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL
);


GO

