CREATE TABLE [dbo].[KpiLableMaster] (
    [KpiLableID]   TINYINT          IDENTITY (1, 1) NOT NULL,
    [KpiLableText] VARCHAR (50)     NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_KpiLableMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_KpiLableMaster] PRIMARY KEY CLUSTERED ([KpiLableID] ASC) WITH (FILLFACTOR = 90)
);


GO

