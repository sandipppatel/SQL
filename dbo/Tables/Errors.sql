CREATE TABLE [dbo].[Errors] (
    [ErrorID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ErrorDateTime]    DATETIME         NOT NULL,
    [ErrorMessage]     VARCHAR (MAX)    NOT NULL,
    [ErrorDescription] VARCHAR (MAX)    NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Errors] PRIMARY KEY CLUSTERED ([ErrorID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

