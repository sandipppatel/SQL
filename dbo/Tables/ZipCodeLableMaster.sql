CREATE TABLE [dbo].[ZipCodeLableMaster] (
    [ZipCodeLableMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [LableName]            VARCHAR (20)     NOT NULL,
    [Created_Date]         DATETIME         DEFAULT (getdate()) NULL,
    [Created_By]           INT              NULL,
    [Modify_Date]          DATETIME         DEFAULT (getdate()) NULL,
    [Modify_By]            INT              NULL,
    [CountryID]            INT              NOT NULL,
    [SSNLable]             VARCHAR (10)     NULL,
    [SSNTitle]             VARCHAR (80)     NULL,
    [TitleText]            VARCHAR (100)    NULL,
    [SSNFORMAT]            NVARCHAR (250)   NULL,
    [ValidateZipCode]      BIT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ZipCodeLableMaster] PRIMARY KEY CLUSTERED ([ZipCodeLableMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ZipCodeLableMaster_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

