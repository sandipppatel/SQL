CREATE TABLE [dbo].[DEJobStateMaster] (
    [StateID]        INT              IDENTITY (1, 1) NOT NULL,
    [StateName]      VARCHAR (100)    NOT NULL,
    [StateShortName] VARCHAR (4)      NULL,
    [CountryID]      INT              NOT NULL,
    [RegionID]       TINYINT          NULL,
    [CompanyID]      INT              NULL,
    [IsActive]       BIT              NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL
);


GO

