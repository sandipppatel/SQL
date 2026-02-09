CREATE TABLE [dbo].[AutismKeywords] (
    [AutismKeywordsID]    INT              IDENTITY (1, 1) NOT NULL,
    [Keyword]             VARCHAR (1000)   NOT NULL,
    [PostiveNegativeFlag] BIT              NULL,
    [IsActive]            BIT              CONSTRAINT [DF_AutismKeywords_IsActive] DEFAULT ((0)) NOT NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_AutismKeywords_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AutismKeywords] PRIMARY KEY CLUSTERED ([AutismKeywordsID] ASC) WITH (FILLFACTOR = 90)
);


GO

