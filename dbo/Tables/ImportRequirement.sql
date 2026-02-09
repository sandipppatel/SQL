CREATE TABLE [dbo].[ImportRequirement] (
    [ImportID]          INT              IDENTITY (1, 1) NOT NULL,
    [ActualRequirement] VARCHAR (MAX)    NOT NULL,
    [ClientID]          INT              NOT NULL,
    [Portal]            VARCHAR (50)     NOT NULL,
    [JobCode]           VARCHAR (50)     NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ImportRequirement] PRIMARY KEY CLUSTERED ([ImportID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

