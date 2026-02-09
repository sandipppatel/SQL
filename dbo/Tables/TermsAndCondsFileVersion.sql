CREATE TABLE [dbo].[TermsAndCondsFileVersion] (
    [TermsAndCondsFileVersionID] INT              IDENTITY (1, 1) NOT NULL,
    [FileVersion]                INT              NULL,
    [FilePath]                   VARCHAR (500)    NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF_TermsAndCondsFileVersion_CreatedDate] DEFAULT (getdate()) NULL,
    [CountryID]                  INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TermsAndCondsFileVersion] PRIMARY KEY CLUSTERED ([TermsAndCondsFileVersionID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

