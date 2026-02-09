CREATE TABLE [dbo].[LanguageMaster] (
    [LanguageID] TINYINT          IDENTITY (1, 1) NOT NULL,
    [Language]   VARCHAR (250)    NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_LanguageMaster] PRIMARY KEY CLUSTERED ([LanguageID] ASC) WITH (FILLFACTOR = 90)
);


GO

