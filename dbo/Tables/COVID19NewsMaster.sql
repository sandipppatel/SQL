CREATE TABLE [dbo].[COVID19NewsMaster] (
    [NewsID]          INT              IDENTITY (1, 1) NOT NULL,
    [NewsTitle]       VARCHAR (250)    NULL,
    [NewsDescription] VARCHAR (MAX)    NULL,
    [NewsLink]        VARCHAR (MAX)    NULL,
    [CategoryID]      INT              NULL,
    [NewsDate]        DATETIME         NULL,
    [ISActive]        INT              NULL,
    [CreatedBy]       INT              NULL,
    [CreatedDate]     DATETIME         NULL,
    [ModifiedBy]      INT              NULL,
    [ModifiedDate]    DATETIME         NULL,
    [NewsStatus]      INT              NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_COVID19NewsMaster] PRIMARY KEY CLUSTERED ([NewsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

