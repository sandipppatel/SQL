CREATE TABLE [dbo].[DEJobCityMaster] (
    [CityID]    INT              IDENTITY (1, 1) NOT NULL,
    [CityName]  VARCHAR (100)    NOT NULL,
    [StateID]   INT              NOT NULL,
    [CompanyID] INT              NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL
);


GO

