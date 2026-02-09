CREATE TABLE [dbo].[IndicatorScoreInstance] (
    [IndicatorScoreInstanceID] INT              IDENTITY (1, 1) NOT NULL,
    [JobTitle]                 VARCHAR (100)    NOT NULL,
    [JobDescription]           VARCHAR (2000)   NOT NULL,
    [ZipCode]                  VARCHAR (20)     NULL,
    [CreatedDate]              DATETIME         CONSTRAINT [DF_IndicatorScoreInstance_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CheckScoreInstance] PRIMARY KEY CLUSTERED ([IndicatorScoreInstanceID] ASC) WITH (FILLFACTOR = 90)
);


GO

