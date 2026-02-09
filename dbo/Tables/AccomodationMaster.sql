CREATE TABLE [dbo].[AccomodationMaster] (
    [AccomodationID]   INT              IDENTITY (1, 1) NOT NULL,
    [AccomodationText] VARCHAR (50)     NOT NULL,
    [CreatedDate]      DATETIME         NOT NULL,
    [CompanyID]        INT              NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AccomodationMaster] PRIMARY KEY CLUSTERED ([AccomodationID] ASC) WITH (FILLFACTOR = 90)
);


GO

