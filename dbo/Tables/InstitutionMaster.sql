CREATE TABLE [dbo].[InstitutionMaster] (
    [InstitutionID]   INT              NOT NULL,
    [CountryID]       INT              NOT NULL,
    [StateID]         INT              NOT NULL,
    [InstitutionName] VARCHAR (250)    NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InstitutionMaster] PRIMARY KEY CLUSTERED ([InstitutionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

