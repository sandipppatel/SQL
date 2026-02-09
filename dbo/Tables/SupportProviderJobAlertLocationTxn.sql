CREATE TABLE [dbo].[SupportProviderJobAlertLocationTxn] (
    [JobAlertLocationTxnID]     INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderJobAlertID] INT              NOT NULL,
    [ZIPCode]                   NVARCHAR (30)    NULL,
    [CityID]                    INT              NULL,
    [StateID]                   INT              NULL,
    [CountryID]                 INT              NULL,
    [Radius]                    INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([JobAlertLocationTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

