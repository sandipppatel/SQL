CREATE TABLE [dbo].[StateMasterTemp] (
    [StateID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [StateName]      VARCHAR (100)    NOT NULL,
    [StateShortName] VARCHAR (3)      NOT NULL,
    [CountryID]      INT              NOT NULL,
    [RegionID]       TINYINT          NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_StateMasterTemp_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_StateMasterTemp] PRIMARY KEY CLUSTERED ([StateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

