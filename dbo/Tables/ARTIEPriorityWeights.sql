CREATE TABLE [dbo].[ARTIEPriorityWeights] (
    [ARTIEPrioritiesWeightID] INT              IDENTITY (1, 1) NOT NULL,
    [ARTIEPriorityWeightName] VARCHAR (255)    NULL,
    [ARTIEPriorityWeight]     DECIMAL (10, 2)  NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ARTIEPrioritiesWeightID] ASC) WITH (FILLFACTOR = 90)
);


GO

