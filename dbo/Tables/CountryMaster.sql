CREATE TABLE [dbo].[CountryMaster] (
    [CountryID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CountryName]      VARCHAR (100)    NOT NULL,
    [CountryShortName] VARCHAR (3)      NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_CountryMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    [CountryCode]      INT              NULL,
    [IsActive]         BIT              NULL,
    [CreatedDate]      DATETIME         NULL,
    [CreatedBy]        INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [ModifiedBy]       INT              NULL,
    [ContinentID]      INT              NULL,
    CONSTRAINT [PK_CountryMaster] PRIMARY KEY CLUSTERED ([CountryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

