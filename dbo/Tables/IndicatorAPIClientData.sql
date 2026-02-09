CREATE TABLE [dbo].[IndicatorAPIClientData] (
    [IndicatorAPIClientDataID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                 INT              NOT NULL,
    [JobDescriprion]           VARCHAR (MAX)    NOT NULL,
    [JobTitle]                 VARCHAR (150)    NULL,
    [Zipcode]                  VARCHAR (50)     NULL,
    [City]                     VARCHAR (50)     NULL,
    [JAI]                      DECIMAL (5, 2)   NULL,
    [LAI]                      DECIMAL (5, 2)   NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    [CreatedDate]              DATETIME         CONSTRAINT [DF__Indicator__Creat__2D9B1A49] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK_IndicatorAPIClientData] PRIMARY KEY CLUSTERED ([IndicatorAPIClientDataID] ASC) WITH (FILLFACTOR = 90)
);


GO

