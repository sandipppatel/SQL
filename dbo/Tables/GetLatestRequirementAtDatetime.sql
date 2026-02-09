CREATE TABLE [dbo].[GetLatestRequirementAtDatetime] (
    [Dtime]          DATETIME         NULL,
    [ID]             INT              IDENTITY (1, 1) NOT NULL,
    [RowDescription] VARCHAR (100)    NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    [IndicatorDtime] DATETIME         NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90)
);


GO

