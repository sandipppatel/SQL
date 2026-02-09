CREATE TABLE [dbo].[ZipCodeByCandidate] (
    [ZipCodeByCandidateID] INT              IDENTITY (1, 1) NOT NULL,
    [ZIPCode]              NVARCHAR (8)     NOT NULL,
    [CityName]             VARCHAR (100)    NULL,
    [Ward]                 VARCHAR (150)    NULL,
    [CreatedDate]          DATETIME         DEFAULT (getdate()) NOT NULL,
    [CandidateID]          INT              NOT NULL,
    [CountryID]            INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ZipCodeByCandidateID] ASC) WITH (FILLFACTOR = 90)
);


GO

