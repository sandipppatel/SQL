CREATE TABLE [dbo].[RegisterCodeUserMap] (
    [RegisterCodeUserMapId] INT              IDENTITY (1, 1) NOT NULL,
    [RegisterCodeId]        INT              NOT NULL,
    [CompanyID]             INT              NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RegisterCodeMap] PRIMARY KEY CLUSTERED ([RegisterCodeUserMapId] ASC) WITH (FILLFACTOR = 90)
);


GO

