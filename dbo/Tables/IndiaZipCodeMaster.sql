CREATE TABLE [dbo].[IndiaZipCodeMaster] (
    [IndiaZIPCodeID] INT              IDENTITY (1, 1) NOT NULL,
    [ZIPCode]        NVARCHAR (15)    NULL,
    [PostOfficeName] VARCHAR (100)    NULL,
    [Taluka]         VARCHAR (50)     NULL,
    [latitude]       DECIMAL (6, 4)   NULL,
    [longitude]      DECIMAL (6, 4)   NULL,
    [CityID]         INT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL
);


GO

