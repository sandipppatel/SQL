CREATE TABLE [dbo].[DuplicateCity] (
    [Cityname]  VARCHAR (500)    NULL,
    [cnt]       INT              NULL,
    [CompanyID] TINYINT          CONSTRAINT [DF_DuplicateCity_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL
);


GO

