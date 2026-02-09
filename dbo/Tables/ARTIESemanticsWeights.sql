CREATE TABLE [dbo].[ARTIESemanticsWeights] (
    [ARTIESemanticsWeightID]   INT              IDENTITY (1, 1) NOT NULL,
    [ARTIESemanticsWeightName] VARCHAR (255)    NULL,
    [ARTIESemanticsWeight]     DECIMAL (10, 2)  NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ARTIESemanticsWeightID] ASC) WITH (FILLFACTOR = 90)
);


GO

