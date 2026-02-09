CREATE TABLE [dbo].[ImpactMaster] (
    [ImpactID]    INT              IDENTITY (1, 1) NOT NULL,
    [Impact]      VARCHAR (250)    NULL,
    [Description] VARCHAR (2000)   NULL,
    [CompanyID]   TINYINT          NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ImpactMaster_1] PRIMARY KEY CLUSTERED ([ImpactID] ASC) WITH (FILLFACTOR = 90)
);


GO

